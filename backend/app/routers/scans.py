import io
import uuid
from pathlib import Path
from typing import List

from fastapi import APIRouter, Depends, File, HTTPException, UploadFile
from PIL import Image, UnidentifiedImageError
from sqlalchemy.orm import Session
from sqlalchemy import func

from ..database import get_db
from ..models import Scan, User
from ..schemas import ScanCreate, ScanOut, ScanStats
from ..deps import get_current_user
from ..saved_herb_model import SavedHerb

router = APIRouter(prefix="/scans", tags=["scans"])

# Scan photos are saved in backend/uploads/ (this file is backend/app/routers/).
UPLOAD_DIR = Path(__file__).resolve().parents[2] / "uploads"
UPLOAD_DIR.mkdir(exist_ok=True)

MAX_IMAGE_BYTES = 10 * 1024 * 1024  # 10 MB


@router.post("/", response_model=ScanOut, status_code=201)
def create_scan(
    payload: ScanCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    new_scan = Scan(
        user_id=current_user.id,
        plant_name=payload.plant_name,
        latin_name=payload.latin_name,
        confidence=payload.confidence,
        saved_to_library=1 if payload.saved_to_library else 0,
    )
    db.add(new_scan)
    db.commit()
    db.refresh(new_scan)
    return new_scan


@router.post("/{scan_id}/image", response_model=ScanOut)
def upload_scan_image(
    scan_id: int,
    image: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Attach the leaf photo to a scan that was already saved."""
    scan = (
        db.query(Scan)
        .filter(Scan.id == scan_id, Scan.user_id == current_user.id)
        .first()
    )
    if scan is None:
        raise HTTPException(status_code=404, detail="Scan not found.")

    data = image.file.read(MAX_IMAGE_BYTES + 1)
    if not data or len(data) > MAX_IMAGE_BYTES:
        raise HTTPException(status_code=400, detail="Invalid image size.")

    try:
        img = Image.open(io.BytesIO(data)).convert("RGB")
    except (UnidentifiedImageError, OSError):
        raise HTTPException(status_code=400, detail="Could not read this image.")

    img.thumbnail((800, 800))  # keeps files small
    filename = f"{uuid.uuid4().hex}.jpg"
    img.save(UPLOAD_DIR / filename, "JPEG", quality=85)

    scan.image_path = filename
    db.commit()
    db.refresh(scan)
    return scan


@router.get("/", response_model=List[ScanOut])
def list_scans(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    scans = (
        db.query(Scan)
        .filter(Scan.user_id == current_user.id)
        .order_by(Scan.created_at.desc())
        .all()
    )
    return scans


@router.get("/stats", response_model=ScanStats)
def get_stats(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    user_scans = db.query(Scan).filter(Scan.user_id == current_user.id)

    total_scans = user_scans.count()
    species_identified = (
        db.query(func.count(func.distinct(Scan.plant_name)))
        .filter(Scan.user_id == current_user.id)
        .scalar()
        or 0
    )
    avg_confidence = (
        db.query(func.avg(Scan.confidence))
        .filter(Scan.user_id == current_user.id)
        .scalar()
        or 0.0
    )
    # Count herbs the user bookmarked in the Herb library.
    saved_to_library = (
        db.query(SavedHerb)
        .filter(SavedHerb.user_id == current_user.id)
        .count()
    )

    return ScanStats(
        total_scans=total_scans,
        species_identified=species_identified,
        avg_confidence=round(float(avg_confidence), 1),
        saved_to_library=saved_to_library,
    )