import { mkdirSync, writeFileSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

const outDir = 'assets/data/medical';
mkdirSync(outDir, { recursive: true });

const datasetVersion = '2026.05.20.1';
const sourceTitle = '《内科学》第10版（人民卫生出版社）';
const reviewPath = join(outDir, 'internal_medicine_review_material.json');

const review = JSON.parse(readFileSync(reviewPath, 'utf8'));

const bodySystemByPart = {
  呼吸系统疾病: 'respiratory',
  循环系统疾病: 'cardiovascular',
  消化系统疾病: 'digestive',
  泌尿系统疾病: 'urinary',
  血液系统疾病: 'general',
  内分泌和代谢性疾病: 'endocrineMetabolic',
  风湿免疫病: 'skinSpine',
  理化因素所致疾病: 'general',
};

const categoryByPart = {
  呼吸系统疾病: 'circulation',
  循环系统疾病: 'circulation',
  消化系统疾病: 'endocrine',
  泌尿系统疾病: 'urinary',
  血液系统疾病: 'endocrine',
  内分泌和代谢性疾病: 'endocrine',
  风湿免疫病: 'spineSkin',
  理化因素所致疾病: 'endocrine',
};

const departmentByPart = {
  呼吸系统疾病: '呼吸内科',
  循环系统疾病: '心血管内科',
  消化系统疾病: '消化内科',
  泌尿系统疾病: '肾内科/泌尿专科',
  血液系统疾病: '血液内科',
  内分泌和代谢性疾病: '内分泌科',
  风湿免疫病: '风湿免疫科',
  理化因素所致疾病: '急诊科/中毒救治',
};

const excludeTitlePatterns = [
  /绪论/,
  /如何学习/,
  /内科学概况/,
  /^总论$/,
  /^概述$/,
  /分类$/,
  /诊疗技术/,
  /治疗技术/,
  /合理应用/,
  /介入治疗/,
  /手术治疗/,
  /呼吸支持技术/,
  /氧疗/,
  /人工气道/,
  /机械通气/,
  /体外膜氧合/,
  /输血和输血反应/,
  /造血干细胞移植/,
  /免疫疗法在血液病中的应用/,
  /临床表现$/,
  /功能诊断$/,
  /定位诊断$/,
  /病因诊断$/,
];

const symptomTerms = [
  '发热', '高热', '低热', '寒战', '畏寒', '咳嗽', '咳痰', '脓痰', '血痰', '咯血', '胸痛',
  '胸闷', '气短', '喘息', '呼吸困难', '端坐呼吸', '夜间阵发性呼吸困难', '心悸', '心慌',
  '晕厥', '头晕', '头痛', '意识障碍', '嗜睡', '昏迷', '抽搐', '乏力', '疲乏', '盗汗',
  '消瘦', '体重下降', '食欲减退', '恶心', '呕吐', '呕血', '反酸', '烧心', '吞咽困难',
  '腹痛', '腹胀', '腹泻', '便秘', '便血', '黑便', '黄疸', '尿频', '尿急', '尿痛', '血尿',
  '蛋白尿', '少尿', '无尿', '多尿', '水肿', '腰痛', '关节痛', '肌痛', '皮疹', '紫癜',
  '贫血', '出血', '鼻出血', '牙龈出血', '淋巴结肿大', '肝脾肿大', '多饮', '多食',
  '多尿', '低血糖', '肥胖', '向心性肥胖', '怕热', '多汗', '怕冷', '震颤', '手抖',
  '月经异常', '闭经', '性功能减退', '口干', '眼干', '雷诺现象', '晨僵', '红肿热痛',
  '休克', '发绀', '呼吸衰竭', '心力衰竭',
];

const redFlagTerms = [
  '休克', '意识障碍', '昏迷', '抽搐', '窒息', '呼吸衰竭', '急性呼吸衰竭', '严重低氧',
  '大咯血', '大量出血', '心脏骤停', '猝死', '急性心肌梗死', '剧烈胸痛', '持续胸痛',
  '血压下降', '少尿', '无尿', '高热不退', '危重', '濒死', '严重感染',
];

function unique(values) {
  return [...new Set(values.map((item) => String(item).trim()).filter(Boolean))];
}

function cleanTitle(title) {
  return title.replace(/^附：/, '').replace(/\s+/g, ' ').trim();
}

function shouldInclude(item) {
  const title = cleanTitle(item.title);
  if (!item.part_title || item.part_title === '绪论') return false;
  if (item.character_count < 300) return false;
  if (excludeTitlePatterns.some((pattern) => pattern.test(title))) return false;
  const hasUsefulClinicalData =
    item.clinical_manifestation_candidates.length > 0 ||
    item.diagnostic_candidates.length > 0 ||
    item.treatment_candidates.length > 0;
  return hasUsefulClinicalData;
}

function slug(index, title) {
  return `internal_${index.toString().padStart(4, '0')}_${Buffer.from(title).toString('hex').slice(0, 16)}`;
}

function extractTerms(item) {
  const text = [
    item.title,
    item.overview,
    ...item.clinical_manifestation_candidates,
    ...item.diagnostic_candidates,
  ].join('\n');
  return unique(symptomTerms.filter((term) => text.includes(term))).slice(0, 14);
}

function redFlags(item) {
  const lines = [
    ...item.clinical_manifestation_candidates,
    ...item.diagnostic_candidates,
    ...item.treatment_candidates,
  ];
  const matchedTerms = redFlagTerms.filter((term) => lines.join('\n').includes(term));
  return unique(matchedTerms).slice(0, 6);
}

function urgencyOf(flags) {
  if (flags.some((flag) => /休克|昏迷|窒息|心脏骤停|猝死|呼吸衰竭|急性心肌梗死/.test(flag))) {
    return 'urgent';
  }
  if (flags.length > 0) return 'soon';
  return 'routine';
}

function summaryOf(item, symptoms) {
  if (symptoms.length > 0) {
    return `${cleanTitle(item.title)}常见线索包括${symptoms.slice(0, 5).join('、')}。`;
  }
  return item.overview || `${cleanTitle(item.title)}为${item.part_title}相关疾病条目。`;
}

function possibleCausesOf(item) {
  return unique(
    item.etiology_candidates
      .map((line) => line.replace(/^【?病因】?/, '').trim())
      .filter((line) => line.length >= 8)
      .map((line) => line.slice(0, 42)),
  ).slice(0, 6);
}

function nextStepOf(item) {
  const department = departmentByPart[item.part_title] ?? '内科';
  const defaultChecksByPart = {
    呼吸系统疾病: ['胸部影像', '肺功能', '血常规'],
    循环系统疾病: ['心电图', '心脏超声', '心肌标志物'],
    消化系统疾病: ['血液生化', '腹部影像', '内镜检查'],
    泌尿系统疾病: ['尿常规', '肾功能', '泌尿系统超声'],
    血液系统疾病: ['血常规', '骨髓检查', '凝血功能'],
    内分泌和代谢性疾病: ['血糖', '激素测定', '血液生化'],
    风湿免疫病: ['自身抗体', '炎症指标', '影像检查'],
    理化因素所致疾病: ['生命体征评估', '毒物筛查', '血气分析'],
  };
  const checks = item.diagnostic_candidates
    .map((line) => line.match(/(?:血常规|尿常规|胸部 CT|胸部 X 线|心电图|超声|肺功能|血气分析|胃镜|肠镜|生化|影像|病原学|培养|抗体|激素|血糖|肌钙蛋白)/)?.[0])
    .filter(Boolean);
  const uniqueChecks = unique([
    ...checks,
    ...(defaultChecksByPart[item.part_title] ?? []),
  ]).slice(0, 3);
  return uniqueChecks.length > 0
    ? `可优先咨询${department}；常用评估包括${uniqueChecks.join('、')}。`
    : `可优先咨询${department}，结合病史、体征和必要检查进一步评估。`;
}

const selected = review.items.filter(shouldInclude);
const items = selected.map((item, index) => {
  const title = cleanTitle(item.title);
  const symptoms = extractTerms(item);
  const flags = redFlags(item);
  return {
    id: slug(index + 1, title),
    title,
    category: categoryByPart[item.part_title] ?? 'endocrine',
    conditionType: 'disease',
    bodySystem: bodySystemByPart[item.part_title] ?? 'general',
    urgency: urgencyOf(flags),
    summary: summaryOf(item, symptoms),
    keywords: unique([
      title,
      item.chapter_title,
      item.section_title,
      item.part_title,
      ...symptoms,
    ]).slice(0, 24),
    commonSymptoms: symptoms,
    redFlags: flags,
    possibleCauses: possibleCausesOf(item),
    selfCare: '记录症状出现时间、诱因、持续时长、伴随表现和既往病史；如出现危险信号，应及时就医。',
    reason: `该条目由${sourceTitle}提取，来源页码 ${item.printed_start_page}-${item.printed_end_page}，用于补充内科疾病与人体表现资料。`,
    nextStep: nextStepOf(item),
    source: 'imported',
    referenceLinks: [],
    contributorName: 'internal medicine textbook seed',
    imagePaths: [],
  };
});

const bundle = {
  schema: 'identifier_symptoms.knowledge.v3',
  datasetVersion,
  exportedAt: '2026-05-20T00:00:00.000',
  sourceTitle,
  sourceReviewMaterial: 'assets/data/medical/internal_medicine_review_material.json',
  itemCount: items.length,
  items,
};

writeFileSync(
  join(outDir, 'symptom_knowledge_internal_medicine_v1_import.json'),
  `${JSON.stringify(bundle, null, 2)}\n`,
  'utf8',
);

const csvRows = [
  ['id', 'title', 'part_title', 'body_system', 'urgency', 'common_symptoms', 'red_flags'],
  ...items.map((item, index) => [
    item.id,
    item.title,
    selected[index].part_title,
    item.bodySystem,
    item.urgency,
    item.commonSymptoms.join('|'),
    item.redFlags.join('|'),
  ]),
];

function csvEscape(value) {
  const text = String(value ?? '');
  return /[",\n]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
}

writeFileSync(
  join(outDir, 'symptom_knowledge_internal_medicine_v1_import.csv'),
  `${csvRows.map((row) => row.map(csvEscape).join(',')).join('\n')}\n`,
  'utf8',
);

console.log(`Generated ${items.length} internal medicine app knowledge items in ${outDir}`);
