#!/usr/bin/env python3
"""Extract a standalone review material package from the Diagnostics textbook PDF.

The output is intentionally a review-oriented intermediate artifact, not the
final app import bundle. It caches page text, splits the first part into symptom
sections, and extracts lightweight candidate lines for later human review.
"""

from __future__ import annotations

import json
import re
from dataclasses import asdict, dataclass
from pathlib import Path
from time import perf_counter

from pypdf import PdfReader


WORKSPACE = Path(__file__).resolve().parents[2]
OUT_DIR = WORKSPACE / "assets" / "data" / "medical"
SOURCE_TITLE = "《诊断学》第10版（人民卫生出版社）第一篇 常见症状"
DATASET_VERSION = "2026.05.20.1"

PDF_CANDIDATES = [
    Path("/Users/hudongxin/Documents/data/Medicine BooK/人卫第十版/19.《诊断学》十版.pdf"),
    Path("/Users/hudongxin/Documents/data/医学/人卫第十版（50本）/19.《诊断学》十版.pdf"),
    Path("/Users/hudongxin/Documents/data/医学/人卫第十版（50 本）/19.《诊断学》十版.pdf"),
]

SECTION_TITLES = [
    ("fever", "发热"),
    ("mucocutaneous_bleeding", "皮肤黏膜出血"),
    ("edema", "水肿"),
    ("cough_sputum", "咳嗽与咳痰"),
    ("hemoptysis", "咯血"),
    ("cyanosis", "发绀"),
    ("dyspnea", "呼吸困难"),
    ("chest_pain", "胸痛"),
    ("palpitation", "心悸"),
    ("nausea_vomiting", "恶心与呕吐"),
    ("heartburn_reflux", "烧心与反流"),
    ("dysphagia", "吞咽困难"),
    ("hematemesis", "呕血"),
    ("hematochezia", "便血"),
    ("abdominal_pain", "腹痛"),
    ("diarrhea", "腹泻"),
    ("constipation", "便秘"),
    ("jaundice", "黄疸"),
    ("low_back_pain", "腰背痛"),
    ("arthralgia", "关节痛"),
    ("hematuria", "血尿"),
    ("urinary_irritation", "尿频、尿急与尿痛"),
    ("urine_volume_change", "少尿、无尿与多尿"),
    ("urinary_incontinence", "尿失禁"),
    ("dysuria", "排尿困难"),
    ("vaginal_bleeding", "阴道流血"),
    ("obesity", "肥胖"),
    ("weight_loss", "消瘦"),
    ("headache", "头痛"),
    ("vertigo", "眩晕"),
    ("syncope", "晕厥"),
    ("convulsion", "抽搐与惊厥"),
    ("consciousness_disorder", "意识障碍"),
    ("sleep_disorder", "睡眠障碍"),
    ("affective_symptoms", "情感症状"),
]

HEADINGS = ("病因", "分类", "发生机制", "临床表现", "伴随症状")
NOISE_PATTERNS = (
    "本节数字资源",
    "本节目标测试",
    "第一篇",
    "常见症状",
)


@dataclass
class PageText:
    page: int
    text: str


@dataclass
class SectionMaterial:
    id: str
    title: str
    start_page: int
    end_page: int
    character_count: int
    overview: str
    candidate_features: list[str]
    candidate_relations: list[str]
    red_flag_candidates: list[str]
    clean_text: str


def find_pdf() -> Path:
    for candidate in PDF_CANDIDATES:
        if candidate.exists():
            return candidate
    raise FileNotFoundError("找不到《诊断学》PDF，请更新 PDF_CANDIDATES")


def normalize_text(text: str) -> str:
    text = text.replace("\u3000", " ")
    text = re.sub(r"[ \t]+", " ", text)
    text = re.sub(r"\n{3,}", "\n\n", text)
    lines = []
    for raw_line in text.splitlines():
        line = raw_line.strip()
        if not line:
            continue
        if any(noise in line for noise in NOISE_PATTERNS):
            continue
        if re.fullmatch(r"\d+", line):
            continue
        lines.append(line)
    return "\n".join(lines)


def load_or_create_page_cache(pdf_path: Path) -> tuple[list[PageText], dict[str, float]]:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    cache_path = OUT_DIR / "diagnostics_textbook_page_cache.json"

    if cache_path.exists():
        t0 = perf_counter()
        payload = json.loads(cache_path.read_text(encoding="utf-8"))
        pages = [PageText(page=item["page"], text=item["text"]) for item in payload["pages"]]
        return pages, {"cache_load_seconds": round(perf_counter() - t0, 2)}

    t0 = perf_counter()
    reader = PdfReader(str(pdf_path))
    pages = []
    for index, page in enumerate(reader.pages, start=1):
        pages.append(PageText(page=index, text=normalize_text(page.extract_text() or "")))
    elapsed = round(perf_counter() - t0, 2)

    cache_path.write_text(
        json.dumps(
            {
                "schema": "identifier_symptoms.pdf_page_cache.v1",
                "sourceTitle": SOURCE_TITLE,
                "sourcePath": str(pdf_path),
                "pageCount": len(pages),
                "pages": [asdict(page) for page in pages],
            },
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )
    return pages, {"pdf_extract_seconds": elapsed}


def section_heading_pattern(title: str) -> re.Pattern[str]:
    compact = "".join(re.escape(char) for char in title)
    loose = r"\s*".join(re.escape(char) for char in title)
    return re.compile(rf"第[一二三四五六七八九十百]+节.*?(?:{compact}|{loose})")


def find_section_starts(pages: list[PageText]) -> list[tuple[str, str, int, int]]:
    starts = []
    search_pages = [page for page in pages if 25 <= page.page <= 95]
    for symptom_id, title in SECTION_TITLES:
        pattern = section_heading_pattern(title)
        found = None
        for page in search_pages:
            match = pattern.search(page.text.replace(" ", ""))
            if match:
                found = (page.page, match.start())
                break
        if found is None:
            continue
        starts.append((symptom_id, title, found[0], found[1]))
    starts.sort(key=lambda item: (item[2], item[3]))
    return starts


def text_for_section(
    pages: list[PageText],
    start: tuple[str, str, int, int],
    next_start: tuple[str, str, int, int] | None,
) -> tuple[int, int, str]:
    start_page = start[2]
    end_page = next_start[2] if next_start else 93
    page_map = {page.page: page.text for page in pages}
    chunks = []
    for page_no in range(start_page, end_page + 1):
        text = page_map.get(page_no, "")
        if page_no == start_page:
            title_pos = text.find(start[1])
            if title_pos >= 0:
                text = text[title_pos:]
        if next_start and page_no == next_start[2]:
            next_pos = text.find(next_start[1])
            if next_pos >= 0:
                text = text[:next_pos]
        chunks.append(text)
    clean_text = normalize_text("\n".join(chunks))
    return start_page, end_page, clean_text


def first_sentence(text: str, title: str) -> str:
    text = re.sub(rf"^.*?{re.escape(title)}", title, text, count=1)
    text = re.sub(r"\s+", "", text)
    parts = re.split(r"[。；]", text)
    for part in parts:
        if len(part) >= 18:
            return f"{part}。"
    return text[:120]


def lines_under_heading(text: str, heading: str) -> list[str]:
    marker_match = re.search(rf"【[^】]*{re.escape(heading)}[^】]*】", text)
    if marker_match is None:
        return []
    tail = text[marker_match.end() :]
    for other in HEADINGS:
        other_match = re.search(rf"【[^】]*{re.escape(other)}[^】]*】", tail)
        if other != heading and other_match is not None:
            tail = tail[: other_match.start()]
    candidates = []
    for line in tail.splitlines():
        line = re.sub(r"^\d+[.．、]\s*", "", line.strip())
        if 12 <= len(line) <= 180:
            candidates.append(line)
    return candidates[:16]


def extract_red_flags(text: str) -> list[str]:
    flags = []
    for line in lines_under_heading(text, "伴随症状"):
        if any(word in line for word in ("休克", "意识", "大量", "突发", "呼吸困难", "晕厥", "抽搐", "血压下降")):
            flags.append(line)
    return flags[:8]


def build_sections(pages: list[PageText]) -> list[SectionMaterial]:
    starts = find_section_starts(pages)
    sections = []
    for index, start in enumerate(starts):
        next_start = starts[index + 1] if index + 1 < len(starts) else None
        start_page, end_page, clean_text = text_for_section(pages, start, next_start)
        symptom_id, title, _, _ = start
        sections.append(
            SectionMaterial(
                id=symptom_id,
                title=title,
                start_page=start_page,
                end_page=end_page,
                character_count=len(clean_text),
                overview=first_sentence(clean_text, title),
                candidate_features=[
                    *lines_under_heading(clean_text, "临床表现")[:8],
                    *lines_under_heading(clean_text, "分类")[:6],
                ][:12],
                candidate_relations=lines_under_heading(clean_text, "病因")[:12],
                red_flag_candidates=extract_red_flags(clean_text),
                clean_text=clean_text,
            )
        )
    return sections


def main() -> None:
    pdf_path = find_pdf()
    pages, metrics = load_or_create_page_cache(pdf_path)
    sections = build_sections(pages)
    output_path = OUT_DIR / "diagnostics_common_symptoms_review_material.json"
    output_path.write_text(
        json.dumps(
            {
                "schema": "identifier_symptoms.diagnostics_review_material.v1",
                "datasetVersion": DATASET_VERSION,
                "sourceTitle": SOURCE_TITLE,
                "sourcePath": str(pdf_path),
                "materialType": "review_intermediate",
                "pageCount": len(pages),
                "sectionCount": len(sections),
                "metrics": metrics,
                "items": [asdict(section) for section in sections],
            },
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )
    print(f"Generated {len(sections)} sections -> {output_path}")
    print(json.dumps(metrics, ensure_ascii=False))


if __name__ == "__main__":
    main()
