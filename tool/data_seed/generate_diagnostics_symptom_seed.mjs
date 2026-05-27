import { mkdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const outDir = 'assets/data/medical';
mkdirSync(outDir, { recursive: true });

const sourceTitle = '《诊断学》第10版（人民卫生出版社）第一篇 常见症状';
const datasetVersion = '2026.05.18.1';

const symptoms = [
  ['fever', '发热', 'general', '发热', ['体温升高', '寒战', '畏寒'], ['高热不退', '意识改变', '抽搐']],
  ['mucocutaneous_bleeding', '皮肤黏膜出血', 'general', '出血', ['瘀点', '瘀斑', '紫癜'], ['大片出血', '鼻出血不止', '血尿或黑便']],
  ['edema', '水肿', 'general', '肿胀', ['眼睑浮肿', '下肢水肿', '按压凹陷'], ['呼吸困难', '尿量明显减少', '全身迅速加重']],
  ['cough_sputum', '咳嗽与咳痰', 'respiratory', '咳嗽', ['干咳', '咳痰', '痰量变化'], ['咯血', '呼吸困难', '高热']],
  ['hemoptysis', '咯血', 'respiratory', '咯血', ['咳血', '血丝痰', '鲜红色血液'], ['大量咯血', '气促', '头晕乏力']],
  ['cyanosis', '发绀', 'cardiovascular', '颜色改变', ['口唇发紫', '指端发紫'], ['呼吸困难', '意识模糊', '胸痛']],
  ['dyspnea', '呼吸困难', 'respiratory', '呼吸', ['气短', '喘憋', '活动后加重'], ['静息气促', '三凹征', '口唇发紫']],
  ['chest_pain', '胸痛', 'cardiovascular', '疼痛', ['胸前区痛', '压榨痛', '呼吸时加重'], ['持续胸痛', '大汗', '呼吸困难']],
  ['palpitation', '心悸', 'cardiovascular', '心跳异常', ['心慌', '心跳快', '心跳不齐'], ['晕厥', '胸痛', '持续心动过速']],
  ['nausea_vomiting', '恶心与呕吐', 'digestive', '胃肠', ['恶心', '呕吐', '反胃'], ['呕血', '剧烈腹痛', '脱水']],
  ['heartburn_reflux', '烧心与反流', 'digestive', '胃肠', ['烧心', '反酸', '食物反流'], ['吞咽困难', '黑便', '进行性消瘦']],
  ['dysphagia', '吞咽困难', 'digestive', '吞咽', ['进食梗阻', '吞咽费力'], ['无法进食', '呛咳', '进行性加重']],
  ['hematemesis', '呕血', 'digestive', '出血', ['呕吐鲜血', '咖啡色呕吐物'], ['头晕', '黑便', '冷汗']],
  ['hematochezia', '便血', 'digestive', '出血', ['鲜血便', '暗红便', '排便滴血'], ['大量便血', '黑便', '头晕乏力']],
  ['abdominal_pain', '腹痛', 'digestive', '疼痛', ['上腹痛', '下腹痛', '绞痛'], ['板状腹', '持续加重', '伴休克表现']],
  ['diarrhea', '腹泻', 'digestive', '胃肠', ['稀便', '水样便', '次数增多'], ['血便', '脱水', '高热']],
  ['constipation', '便秘', 'digestive', '排便', ['排便减少', '粪便干结', '排便困难'], ['腹胀呕吐', '便血', '停止排气排便']],
  ['jaundice', '黄疸', 'digestive', '颜色改变', ['皮肤发黄', '巩膜黄染', '尿色加深'], ['发热寒战', '意识改变', '腹痛明显']],
  ['low_back_pain', '腰背痛', 'musculoskeletal', '疼痛', ['腰痛', '背痛', '活动受限'], ['下肢无力', '大小便异常', '外伤后剧痛']],
  ['arthralgia', '关节痛', 'musculoskeletal', '疼痛', ['关节痛', '红肿热痛', '晨僵'], ['高热', '多个关节红肿', '活动明显受限']],
  ['hematuria', '血尿', 'urinary', '尿液异常', ['尿色发红', '洗肉水样尿'], ['腰痛', '尿不出', '血块']],
  ['urinary_irritation', '尿频、尿急与尿痛', 'urinary', '排尿', ['尿频', '尿急', '尿痛'], ['发热腰痛', '血尿', '孕期症状']],
  ['urine_volume_change', '少尿、无尿与多尿', 'urinary', '尿量', ['尿量减少', '无尿', '尿量增多'], ['无尿', '意识改变', '明显口渴脱水']],
  ['urinary_incontinence', '尿失禁', 'urinary', '排尿', ['漏尿', '控制不住排尿'], ['会阴麻木', '下肢无力', '急性发生']],
  ['dysuria', '排尿困难', 'urinary', '排尿', ['排尿费力', '尿线变细', '尿潴留'], ['完全尿不出', '下腹胀痛', '发热']],
  ['vaginal_bleeding', '阴道流血', 'gynecology', '出血', ['非经期出血', '经量异常', '接触性出血'], ['妊娠相关出血', '大量出血', '晕厥']],
  ['obesity', '肥胖', 'endocrineMetabolic', '体重', ['体重增加', '腰围增加'], ['短期快速增加', '浮肿', '呼吸暂停']],
  ['weight_loss', '消瘦', 'general', '体重', ['体重下降', '食欲减退'], ['短期明显消瘦', '吞咽困难', '黑便']],
  ['headache', '头痛', 'nervous', '疼痛', ['头痛', '搏动痛', '胀痛'], ['突发最严重头痛', '意识改变', '肢体无力']],
  ['vertigo', '眩晕', 'nervous', '神经', ['天旋地转', '恶心', '平衡差'], ['说话不清', '肢体无力', '持续不缓解']],
  ['syncope', '晕厥', 'nervous', '意识', ['短暂意识丧失', '眼前发黑'], ['胸痛', '心悸', '反复发作']],
  ['convulsion', '抽搐与惊厥', 'nervous', '神经', ['肢体抽动', '牙关紧闭', '意识丧失'], ['持续抽搐', '发热', '首次发作']],
  ['consciousness_disorder', '意识障碍', 'nervous', '意识', ['嗜睡', '昏睡', '昏迷'], ['突发', '抽搐', '偏瘫']],
  ['sleep_disorder', '睡眠障碍', 'general', '睡眠', ['失眠', '嗜睡', '睡眠中异常行为'], ['呼吸暂停', '日间嗜睡明显', '伤人伤己风险']],
  ['affective_symptoms', '情感症状', 'general', '情绪', ['情绪低落', '焦虑', '兴趣下降'], ['自伤想法', '明显功能受损', '伴精神行为异常']],
];

const bodySystemMap = {
  general: 'general',
  respiratory: 'respiratory',
  cardiovascular: 'cardiovascular',
  digestive: 'digestive',
  urinary: 'urinary',
  musculoskeletal: 'skinSpine',
  gynecology: 'general',
  endocrineMetabolic: 'endocrineMetabolic',
  nervous: 'nervous',
};

const categoryMap = {
  general: 'endocrine',
  respiratory: 'circulation',
  cardiovascular: 'circulation',
  digestive: 'endocrine',
  urinary: 'urinary',
  musculoskeletal: 'spineSkin',
  gynecology: 'endocrine',
  endocrineMetabolic: 'endocrine',
  nervous: 'endocrine',
};

function csvEscape(value) {
  const text = Array.isArray(value) ? value.join('|') : String(value ?? '');
  return /[",\n]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
}

function writeCsv(fileName, rows, headers) {
  const lines = [
    headers.join(','),
    ...rows.map((row) => headers.map((header) => csvEscape(row[header])).join(',')),
  ];
  writeFileSync(join(outDir, fileName), `${lines.join('\n')}\n`, 'utf8');
}

writeCsv(
  'diagnostic_symptoms_zh_v2.csv',
  symptoms.map(([id, title, bodySystem, family, examples, redFlags], index) => ({
    id,
    order: index + 1,
    symptom_title: title,
    symptom_family: family,
    body_system: bodySystem,
    user_observable: 'true',
    examples,
    red_flags: redFlags,
    source_title: sourceTitle,
  })),
  ['id', 'order', 'symptom_title', 'symptom_family', 'body_system', 'user_observable', 'examples', 'red_flags', 'source_title'],
);

const symptomCatalog = {
  schema: 'identifier_symptoms.diagnostic_symptoms.v2',
  datasetVersion,
  sourceTitle,
  items: symptoms.map(([id, title, bodySystem, family, examples, redFlags], index) => ({
    id,
    order: index + 1,
    title,
    family,
    bodySystem,
    examples,
    redFlags,
    userObservable: true,
  })),
};

writeFileSync(
  join(outDir, 'diagnostic_symptoms_zh_v2.json'),
  `${JSON.stringify(symptomCatalog, null, 2)}\n`,
  'utf8',
);

const importBundle = {
  schema: 'identifier_symptoms.knowledge.v3',
  datasetVersion,
  exportedAt: '2026-05-18T00:00:00.000',
  items: symptoms.map(([id, title, bodySystem, family, examples, redFlags]) => ({
    id: `diagnostic_${id}`,
    title,
    category: categoryMap[bodySystem],
    conditionType: 'symptomPattern',
    bodySystem: bodySystemMap[bodySystem],
    urgency: redFlags.length > 0 ? 'soon' : 'routine',
    summary: `${title}属于诊断学常见症状主题，可结合出现方式、伴随表现和危险信号继续判断。`,
    keywords: [...new Set([title, family, ...examples])],
    commonSymptoms: examples,
    redFlags,
    possibleCauses: [],
    selfCare: '记录出现时间、诱因、持续时长和伴随表现；如出现危险信号，应及时就医。',
    reason: `该条目依据${sourceTitle}整理，用于帮助把用户描述归入标准症状主题。`,
    nextStep: '继续补充部位、持续时间、诱因和伴随症状，以便进一步缩小可能范围。',
    source: 'imported',
    referenceLinks: [],
    contributorName: 'diagnostics textbook seed',
    imagePaths: [],
  })),
};

writeFileSync(
  join(outDir, 'symptom_knowledge_diagnostics_v2_import.json'),
  `${JSON.stringify(importBundle, null, 2)}\n`,
  'utf8',
);

console.log(`Generated ${symptoms.length} diagnostic symptom topics in ${outDir}`);
