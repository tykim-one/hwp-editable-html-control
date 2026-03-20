from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path


@dataclass
class ExtractionPaths:
    source_hwp: Path
    raw_xml: Path
    raw_text: Path
    normalized_json: Path
    determinism_report: Path
    gap_report: Path
