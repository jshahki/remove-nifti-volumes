# remove-nifti-volumes

```sh
SCRATCH_DIR="/scratch/st-toddwood-1/$USER"

mkdir -p "$SCRATCH_DIR"

cd "$SCRATCH_DIR"

git clone -b https://github.com/jshahki/remove-nifti-volumes.git

cd /scratch/st-toddwood-1/$USER/remove-nifti-volumes
```

```sh
INPUT_DIR="/scratch/st-toddwood-1/$USER/remove-nifti-volumes/data"

N_FILES=$(find "$INPUT_DIR" -type f -name "*bold.nii.gz" | wc -l)

mkdir -p logs

sbatch --array=0-$((N_FILES - 1))%200 remove_initial_volumes.sh
```
