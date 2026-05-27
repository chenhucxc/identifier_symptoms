#!/usr/bin/env python3
"""Extract a standalone review material package from Internal Medicine 10e.

This creates a cache-first intermediate dataset. It parses the table of
contents, maps printed pages to PDF pages, slices each TOC entry, and extracts
candidate lines under common clinical headings for later review.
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
PDF_PATH = Path("/Users/hudongxin/Documents/data/Medicine BooK/人卫第十版/21.内科学 第10版.pdf")
SOURCE_TITLE = "《内科学》第10版（人民卫生出版社）"
DATASET_VERSION = "2026.05.20.1"
PRINTED_TO_PDF_OFFSET = 31
TOC_PAGES = range(18, 32)

CLINICAL_HEADINGS = (
    "病因",
    "发病机制",
    "病理",
    "病理生理",
    "临床表现",
    "实验室和其他检查",
    "实验室和其他辅助检查",
    "诊断",
    "鉴别诊断",
    "治疗",
    "预后",
    "预防",
)

NOISE_PATTERNS = (
    "本节数字资源",
    "本章数字资源",
    "本节目标测试",
    "本章目标测试",
    "྘Ď",
    "JOEE",
)

CHINESE_NUMERAL_PREFIX = "一二三四五六七八九十"


@dataclass
class PageText:
    page: int
    text: str


@dataclass
class TocEntry:
    id: str
    level: str
    title: str
    printed_page: int
    pdf_page: int
    part_title: str
    chapter_title: str
    section_title: str


@dataclass
class InternalMedicineMaterial:
    id: str
    level: str
    title: str
    part_title: str
    chapter_title: str
    section_title: str
    printed_start_page: int
    printed_end_page: int
    pdf_start_page: int
    pdf_end_page: int
    character_count: int
    overview: str
    etiology_candidates: list[str]
    mechanism_candidates: list[str]
    clinical_manifestation_candidates: list[str]
    diagnostic_candidates: list[str]
    treatment_candidates: list[str]
    prognosis_candidates: list[str]
    clean_text: str


def normalize_text(text: str) -> str:
    text = text.replace("\u3000", " ")
    text = text.replace("\u2003", " ")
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
    cache_path = OUT_DIR / "internal_medicine_textbook_page_cache.json"

    if cache_path.exists():
        t0 = perf_counter()
        payload = json.loads(cache_path.read_text(encoding="utf-8"))
        pages = [PageText(page=item["page"], text=item["text"]) for item in payload["pages"]]
        return pages, {"cache_load_seconds": round(perf_counter() - t0, 2)}

    if not pdf_path.exists():
        raise FileNotFoundError(f"找不到 PDF：{pdf_path}")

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


def parse_toc_line(line: str) -> tuple[str, str, int] | None:
    clean = line.replace("\u2003", " ").replace("\u3000", " ")
    clean = re.sub(r"\s+", " ", clean).strip()
    if not clean or "推荐阅读" in clean:
        return None
    match = re.match(r"(.+?)\s*[.·．]{3,}.*?(\d+)\s*$", clean)
    if not match:
        match = re.match(r"(.+?)\s+(\d+)\s*$", clean)
    if not match:
        return None

    title = match.group(1).strip(" .·．")
    printed_page = int(match.group(2))
    if title in {"目录"} or not title:
        return None

    if re.match(r"第[一二三四五六七八九十百]+篇", title):
        level = "part"
    elif re.match(r"第[一二三四五六七八九十百]+章", title):
        level = "chapter"
    elif re.match(r"第[一二三四五六七八九十百]+节", title):
        level = "section"
    elif title.startswith("［附") or title.startswith("[附"):
        level = "appendix"
    elif re.match(rf"[{CHINESE_NUMERAL_PREFIX}]+、", title):
        level = "subsection"
    else:
        return None

    title = re.sub(r"^第[一二三四五六七八九十百]+[篇章节]\s*", "", title)
    title = re.sub(r"^［附\s*\d*］\s*", "附：", title)
    title = re.sub(r"^\[附\s*\d*\]\s*", "附：", title)
    title = re.sub(rf"^[{CHINESE_NUMERAL_PREFIX}]+、\s*", "", title)
    title = title.strip()
    return level, title, printed_page


def slugify(text: str, index: int) -> str:
    ascii_part = re.sub(r"[^A-Za-z0-9]+", "_", text).strip("_").lower()
    if ascii_part:
        return f"internal_{index:04d}_{ascii_part[:40]}"
    return f"internal_{index:04d}"


def parse_toc(pages: list[PageText]) -> list[TocEntry]:
    raw_entries: list[tuple[str, str, int]] = []
    page_map = {page.page: page.text for page in pages}
    for page_no in TOC_PAGES:
        for line in page_map.get(page_no, "").splitlines():
            parsed = parse_toc_line(line)
            if parsed is not None:
                raw_entries.append(parsed)

    entries: list[TocEntry] = []
    current_part = ""
    current_chapter = ""
    current_section = ""
    for index, (level, title, printed_page) in enumerate(raw_entries, start=1):
        if level == "part":
            current_part = title
            current_chapter = ""
            current_section = ""
        elif level == "chapter":
            current_chapter = title
            current_section = ""
        elif level == "section":
            current_section = title
        entries.append(
            TocEntry(
                id=slugify(title, index),
                level=level,
                title=title,
                printed_page=printed_page,
                pdf_page=printed_page + PRINTED_TO_PDF_OFFSET,
                part_title=current_part,
                chapter_title=current_chapter,
                section_title=current_section,
            )
        )

    deduped: list[TocEntry] = []
    seen = set()
    for entry in entries:
        key = (entry.level, entry.title, entry.printed_page, entry.part_title, entry.chapter_title)
        if key in seen:
            continue
        seen.add(key)
        deduped.append(entry)
    return deduped


def first_sentence(text: str, title: str) -> str:
    trimmed = re.sub(r"\s+", "", text)
    title_pos = trimmed.find(title)
    if title_pos >= 0:
        trimmed = trimmed[title_pos:]
    parts = re.split(r"[。；]", trimmed)
    for part in parts:
        if 24 <= len(part) <= 180:
            return f"{part}。"
    return trimmed[:160]


def lines_under_heading(text: str, heading: str, limit: int = 12) -> list[str]:
    marker_match = re.search(rf"【[^】]*{re.escape(heading)}[^】]*】", text)
    if marker_match is None:
        return []
    tail = text[marker_match.end() :]
    other_positions = []
    for other in CLINICAL_HEADINGS:
        if other == heading:
            continue
        other_match = re.search(rf"【[^】]*{re.escape(other)}[^】]*】", tail)
        if other_match is not None:
            other_positions.append(other_match.start())
    if other_positions:
        tail = tail[: min(other_positions)]

    candidates = []
    for line in tail.splitlines():
        line = re.sub(r"^[（(]?[一二三四五六七八九十]+[）)、.．]\s*", "", line.strip())
        line = re.sub(r"^\d+[.．、]\s*", "", line)
        if 16 <= len(line) <= 220:
            candidates.append(line)
    return candidates[:limit]


def slice_text_for_entry(
    pages: list[PageText],
    entry: TocEntry,
    next_entry: TocEntry | None,
) -> tuple[int, int, str]:
    page_map = {page.page: page.text for page in pages}
    start_pdf = max(1, entry.pdf_page)
    end_pdf = min((next_entry.pdf_page if next_entry else len(pages)) - 1, len(pages))
    if end_pdf < start_pdf:
        end_pdf = start_pdf

    chunks = []
    for page_no in range(start_pdf, end_pdf + 1):
        text = page_map.get(page_no, "")
        if page_no == start_pdf:
            pos = text.find(entry.title)
            if pos >= 0:
                text = text[pos:]
        if next_entry and page_no == next_entry.pdf_page:
            pos = text.find(next_entry.title)
            if pos >= 0:
                text = text[:pos]
        chunks.append(text)
    return start_pdf, end_pdf, normalize_text("\n".join(chunks))


def build_material(pages: list[PageText], entries: list[TocEntry]) -> list[InternalMedicineMaterial]:
    material = []
    level_rank = {
        "part": 0,
        "chapter": 1,
        "section": 2,
        "appendix": 3,
        "subsection": 3,
    }
    for index, entry in enumerate(entries):
        if entry.level == "part":
            continue
        next_entry = entries[index + 1] if index + 1 < len(entries) else None
        if (
            next_entry is not None
            and next_entry.printed_page == entry.printed_page
            and level_rank.get(next_entry.level, 9) > level_rank.get(entry.level, 9)
        ):
            continue
        start_pdf, end_pdf, clean_text = slice_text_for_entry(pages, entry, next_entry)
        if len(clean_text) < 80:
            continue
        printed_end = (next_entry.printed_page - 1) if next_entry else end_pdf - PRINTED_TO_PDF_OFFSET
        material.append(
            InternalMedicineMaterial(
                id=entry.id,
                level=entry.level,
                title=entry.title,
                part_title=entry.part_title,
                chapter_title=entry.chapter_title,
                section_title=entry.section_title,
                printed_start_page=entry.printed_page,
                printed_end_page=max(entry.printed_page, printed_end),
                pdf_start_page=start_pdf,
                pdf_end_page=end_pdf,
                character_count=len(clean_text),
                overview=first_sentence(clean_text, entry.title),
                etiology_candidates=lines_under_heading(clean_text, "病因"),
                mechanism_candidates=[
                    *lines_under_heading(clean_text, "发病机制", limit=8),
                    *lines_under_heading(clean_text, "病理生理", limit=6),
                ][:12],
                clinical_manifestation_candidates=lines_under_heading(clean_text, "临床表现"),
                diagnostic_candidates=[
                    *lines_under_heading(clean_text, "实验室和其他检查", limit=6),
                    *lines_under_heading(clean_text, "实验室和其他辅助检查", limit=6),
                    *lines_under_heading(clean_text, "诊断", limit=8),
                    *lines_under_heading(clean_text, "鉴别诊断", limit=4),
                ][:16],
                treatment_candidates=lines_under_heading(clean_text, "治疗", limit=16),
                prognosis_candidates=[
                    *lines_under_heading(clean_text, "预后", limit=6),
                    *lines_under_heading(clean_text, "预防", limit=6),
                ][:12],
                clean_text=clean_text,
            )
        )
    return material


def main() -> None:
    pages, metrics = load_or_create_page_cache(PDF_PATH)
    entries = parse_toc(pages)
    material = build_material(pages, entries)

    output_path = OUT_DIR / "internal_medicine_review_material.json"
    output_path.write_text(
        json.dumps(
            {
                "schema": "identifier_symptoms.internal_medicine_review_material.v1",
                "datasetVersion": DATASET_VERSION,
                "sourceTitle": SOURCE_TITLE,
                "sourcePath": str(PDF_PATH),
                "materialType": "review_intermediate",
                "pageCount": len(pages),
                "tocEntryCount": len(entries),
                "itemCount": len(material),
                "printedToPdfOffset": PRINTED_TO_PDF_OFFSET,
                "metrics": metrics,
                "toc": [asdict(entry) for entry in entries],
                "items": [asdict(item) for item in material],
            },
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )

    counts = {
        "toc_entries": len(entries),
        "items": len(material),
        "etiology_candidates": sum(len(item.etiology_candidates) for item in material),
        "clinical_manifestation_candidates": sum(
            len(item.clinical_manifestation_candidates) for item in material
        ),
        "diagnostic_candidates": sum(len(item.diagnostic_candidates) for item in material),
        "treatment_candidates": sum(len(item.treatment_candidates) for item in material),
    }
    print(f"Generated {len(material)} items -> {output_path}")
    print(json.dumps({**metrics, **counts}, ensure_ascii=False))


if __name__ == "__main__":
    main()
