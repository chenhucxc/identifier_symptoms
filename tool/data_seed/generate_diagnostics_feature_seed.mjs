import { mkdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const outDir = 'assets/data/medical';
mkdirSync(outDir, { recursive: true });

const datasetVersion = '2026.05.18.1';
const sourceTitle = '《诊断学》第10版（人民卫生出版社）第一篇 常见症状';

const features = [
  ['fever', '发热', '热度', '低热', '37.3～38℃'],
  ['fever', '发热', '热度', '中等度热', '38.1～39℃'],
  ['fever', '发热', '热度', '高热', '39.1～41℃'],
  ['fever', '发热', '热度', '超高热', '41℃以上'],
  ['fever', '发热', '起病方式', '骤升型', '数小时内升至高热，常伴寒战'],
  ['fever', '发热', '起病方式', '缓升型', '数日内逐渐升高'],
  ['cough_sputum', '咳嗽与咳痰', '痰液特征', '铁锈色痰', '提示肺炎球菌肺炎线索'],
  ['cough_sputum', '咳嗽与咳痰', '痰液特征', '粉红色泡沫样痰', '提示肺水肿线索'],
  ['cough_sputum', '咳嗽与咳痰', '痰液特征', '恶臭痰', '提示厌氧菌感染线索'],
  ['cough_sputum', '咳嗽与咳痰', '痰量', '大量痰', '常见于支气管扩张、肺脓肿等'],
  ['hemoptysis', '咯血', '出血量', '痰中带血', '少量咯血的常见表现'],
  ['hemoptysis', '咯血', '出血量', '小量咯血', '每日咯血量较少'],
  ['hemoptysis', '咯血', '出血量', '中等量咯血', '需要结合生命体征判断风险'],
  ['hemoptysis', '咯血', '出血量', '大咯血', '可致窒息，需高度警惕'],
  ['dyspnea', '呼吸困难', '类型', '吸气性', '吸气显著费力，可见三凹征'],
  ['dyspnea', '呼吸困难', '类型', '呼气性', '呼气费力、呼气延长，常伴哮鸣音'],
  ['dyspnea', '呼吸困难', '类型', '混合性', '吸气和呼气均费力'],
  ['dyspnea', '呼吸困难', '类型', '心源性', '活动或卧位加重，坐位缓解'],
  ['chest_pain', '胸痛', '疼痛性质', '撕裂样痛', '可见于自发性气胸'],
  ['chest_pain', '胸痛', '疼痛性质', '压榨样痛', '需注意心绞痛或心肌梗死'],
  ['chest_pain', '胸痛', '疼痛性质', '刀割样或触电样痛', '可见于肋间神经痛'],
  ['chest_pain', '胸痛', '疼痛性质', '烧灼样痛', '可见于反流性食管炎'],
  ['abdominal_pain', '腹痛', '机制', '内脏性腹痛', '部位不确切，常伴恶心出汗'],
  ['abdominal_pain', '腹痛', '机制', '躯体性腹痛', '定位准确，持续剧烈，咳嗽时加重'],
  ['abdominal_pain', '腹痛', '机制', '牵涉痛', '可放射到相应体表部位'],
  ['jaundice', '黄疸', '分类', '溶血性黄疸', '常见浅柠檬色，可伴贫血'],
  ['jaundice', '黄疸', '分类', '肝细胞性黄疸', '可伴乏力、食欲减退'],
  ['jaundice', '黄疸', '分类', '胆汁淤积性黄疸', '尿色深、粪色浅或呈白陶土色'],
];

function csvEscape(value) {
  const text = String(value ?? '');
  return /[",\n]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
}

function writeCsv(fileName, rows, headers) {
  const lines = [
    headers.join(','),
    ...rows.map((row) => headers.map((header) => csvEscape(row[header])).join(',')),
  ];
  writeFileSync(join(outDir, fileName), `${lines.join('\n')}\n`, 'utf8');
}

const rows = features.map(([symptomId, symptomTitle, dimension, label, cue], index) => ({
  id: `diagnostic_feature_${index + 1}`,
  symptom_id: symptomId,
  symptom_title: symptomTitle,
  dimension,
  label,
  cue,
  source_title: sourceTitle,
}));

writeCsv(
  'diagnostic_symptom_features_v3.csv',
  rows,
  ['id', 'symptom_id', 'symptom_title', 'dimension', 'label', 'cue', 'source_title'],
);

writeFileSync(
  join(outDir, 'diagnostic_symptom_features_v3.json'),
  `${JSON.stringify(
    {
      schema: 'identifier_symptoms.diagnostic_features.v3',
      datasetVersion,
      sourceTitle,
      items: rows,
    },
    null,
    2,
  )}\n`,
  'utf8',
);

console.log(`Generated ${rows.length} diagnostic symptom features in ${outDir}`);
