#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: run.sh <smoke|full|subset> [--limit N] [--tag NAME] [--no-lrp]

Modes:
  smoke   Use the 10-image smoke-test annotation (aitod_test_v1_1.0_first10.json)
  full    Run on the full test annotation (aitod_test_v1_1.0.json)
  subset  Create (or reuse) a subset annotation limited to N images (requires --limit)

Options:
  --limit N   Number of images for subset mode (also usable with other modes to override)
  --tag NAME  Extra tag appended to the log folder name
  --no-lrp    Disable LRP metrics (default: enabled)
EOF
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$SCRIPT_DIR"
DNTR_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
WORK_ROOT="$(cd "$DNTR_ROOT/.." && pwd)"
VENV_DIR="$WORK_ROOT/venv"

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

MODE="$1"
shift

LIMIT=""
TAG=""
WITH_LRP="True"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --limit)
      LIMIT="$2"
      shift 2
      ;;
    --tag)
      TAG="$2"
      shift 2
      ;;
    --no-lrp)
      WITH_LRP="False"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

ACTIVATE="$VENV_DIR/bin/activate"
if [[ ! -f "$ACTIVATE" ]]; then
  echo "Virtualenv not found at $ACTIVATE" >&2
  exit 1
fi

BASE_ANN="data/aitod/annotations/aitod_test_v1_1.0.json"
SMOKE_ANN="data/aitod/annotations/aitod_test_v1_1.0_first10.json"
SUBSET_DIR="data/aitod/annotations/subsets"
mkdir -p "$SUBSET_DIR"

ann_file=""
run_label=""

case "$MODE" in
  smoke)
    ann_file="$SMOKE_ANN"
    run_label="smoke10"
    [[ -n "$LIMIT" ]] && run_label="smoke${LIMIT}"
    ;;
  full)
    ann_file="$BASE_ANN"
    run_label="full"
    ;;
  subset)
    if [[ -z "$LIMIT" ]]; then
      echo "subset mode requires --limit N" >&2
      exit 1
    fi
    ;;
  *)
    echo "Unknown mode: $MODE" >&2
    usage
    exit 1
    ;;
esac

if [[ -n "$LIMIT" ]]; then
  subset_file="$SUBSET_DIR/aitod_test_v1_1.0_first${LIMIT}.json"
  if [[ ! -f "$subset_file" ]]; then
    python - "$subset_file" "$BASE_ANN" "$LIMIT" <<'PY'
import json
import sys
from pathlib import Path

subset_path = Path(sys.argv[1])
source_path = Path(sys.argv[2])
limit = int(sys.argv[3])

with source_path.open() as f:
    data = json.load(f)

images = data["images"][:limit]
image_ids = {img["id"] for img in images}
annotations = [ann for ann in data["annotations"] if ann["image_id"] in image_ids]
subset = dict(data)
subset["images"] = images
subset["annotations"] = annotations

subset_path.parent.mkdir(parents=True, exist_ok=True)
with subset_path.open("w") as f:
    json.dump(subset, f)
print(f"Wrote subset to {subset_path} ({len(images)} images, {len(annotations)} annotations)")
PY
  fi
  ann_file="$subset_file"
  run_label="subset${LIMIT}"
fi

if [[ ! -f "$ann_file" ]]; then
  echo "Annotation file not found: $ann_file" >&2
  exit 1
fi

run_ts="$(date +%Y%m%d_%H%M%S)"
if [[ -n "$TAG" ]]; then
  run_label="${run_label}_${TAG}"
fi
run_dir="$REPO_ROOT/logs/${run_ts}_${run_label}"
mkdir -p "$run_dir"

log_file="$run_dir/run.log"
results_pkl="$run_dir/results.pkl"

echo ">>> Run info"
echo "Mode       : $MODE"
echo "Limit      : ${LIMIT:-'-'}"
echo "Annotation : $ann_file"
echo "Logs       : $log_file"
echo "Results    : $results_pkl"

source "$ACTIVATE"
cd "$REPO_ROOT"

set -x
python tools/test.py \
  configs/aitod-dntr/aitod_DNTR_mask.py \
  work_dirs/aitod_DNTR_mask/AI-TODv1_map_27.2.pth \
  --cfg-options \
    data.test.ann_file="$ann_file" \
    data.test.img_prefix="data/aitod/images/test/" \
    data.samples_per_gpu=1 \
    data.workers_per_gpu=2 \
  --eval bbox \
  --eval-options with_lrp=$WITH_LRP classwise=False classwise_lrp=False metric_items="['mAP','mAP_50','mAP_75','mAP_vt','mAP_t','mAP_s','mAP_m']" \
  --out "$results_pkl" \
  2>&1 | tee "$log_file"
