
#!/bin/bash
#SBATCH --job-name=remove_volumes
#SBATCH --account=st-toddwood-1
#SBATCH --nodes=1
#SBATCH --time=02:00:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=16G
#SBATCH --output=logs/remove_volumes_%A_%a.out
#SBATCH --error=logs/remove_volumes_%A_%a.err

set -euo pipefail

module purge
module load gcc/9.4.0
module load matlab/R2024b

export MATLAB_PREFDIR="$SLURM_TMPDIR/matlab_prefs"
mkdir -p "$MATLAB_PREFDIR"
mkdir -p logs

# --------------------------------------------------
# Configuration
# --------------------------------------------------

REPO_DIR="/scratch/st-toddwood-1/$USER/remove-nifti-volumes"

INPUT_DIR="$REPO_DIR/data"
OUTPUT_DIR="$REPO_DIR/derivatives"

MATLAB_SCRIPT="$REPO_DIR/scripts/remove_initial_volumes.m"

# Number of initial volumes to remove
N_REMOVE=4

# --------------------------------------------------
# Find all matching NIfTI files
# --------------------------------------------------

mapfile -d '' FILES < <(
    find "$INPUT_DIR" -type f -name "*bold.nii.gz" -print0 | sort -z
)

N_FILES=${#FILES[@]}

if [ "$N_FILES" -eq 0 ]; then
    echo "No *bold.nii.gz files found in $INPUT_DIR"
    exit 1
fi

echo "Found $N_FILES files."

# --------------------------------------------------
# Select file for this SLURM array task
# --------------------------------------------------

FILE_INDEX=$SLURM_ARRAY_TASK_ID

if [ "$FILE_INDEX" -ge "$N_FILES" ]; then
    echo "Invalid array index: $FILE_INDEX"
    exit 1
fi

INPUT_FILE="${FILES[$FILE_INDEX]}"

# Preserve directory structure in output
RELATIVE_PATH="${INPUT_FILE#$INPUT_DIR/}"
OUTPUT_FILE="$OUTPUT_DIR/$RELATIVE_PATH"

mkdir -p "$(dirname "$OUTPUT_FILE")"

echo "Input: $INPUT_FILE"
echo "Output: $OUTPUT_FILE"
echo "Removing first $N_REMOVE volumes."

# --------------------------------------------------
# Run MATLAB
# --------------------------------------------------

matlab -nodisplay -nosplash -nodesktop -r "
    try
        addpath('$REPO_DIR/scripts');

        remove_initial_volumes( ...
            '$INPUT_FILE', ...
            '$OUTPUT_FILE', ...
            $N_REMOVE);

        exit(0);

    catch ME
        disp(getReport(ME, 'extended'));
        exit(1);
    end
"

echo "Finished processing: $INPUT_FILE"
