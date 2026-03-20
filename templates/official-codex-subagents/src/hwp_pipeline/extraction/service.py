from __future__ import annotations

from .models import ExtractionPaths


def run_extraction_pipeline(paths: ExtractionPaths) -> dict:
    """Starter extraction module entrypoint.

    This is an intentionally small scaffold so future W2 work has a stable module entrypoint.
    Replace the placeholder implementation with real extraction + normalization behavior as the project evolves.
    """
    return {
        "status": "BLOCKED",
        "summary": "Extraction module scaffold is present but not yet implemented.",
        "source": str(paths.source_hwp),
        "normalized": str(paths.normalized_json),
    }
