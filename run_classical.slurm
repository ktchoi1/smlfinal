#!/bin/bash
#SBATCH --job-name=classical         # name shown by squeue
#SBATCH --nodes=1                    # one computer
#SBATCH --ntasks=1                   # one program
#SBATCH --cpus-per-task=8            # CPU cores (random forest and kNN use them all)
#SBATCH --mem=32G                    # the cached features are about 1 GB; standardizing and PCA make copies
#SBATCH --time=01:00:00              # time limit (hh:mm:ss); the job is stopped after this
#SBATCH --output=%x-%j.out           # log file: <job name>-<job id>.out in this folder
#SBATCH --mail-type=end,fail         # email when the job ends or fails
##SBATCH --mail-user=<YourNetID>@princeton.edu   # remove one '#' and fill in to get the emails
# CPU only: there is no --gres=gpu line on purpose.

# Run from the folder that has features/ (created by run_project.slurm) and classical_adroit.py:
#     sbatch run_classical.slurm                      # trains on a 40,000-image stratified subsample of train
#     sbatch run_classical.slurm --max-train 0        # all 121,248 training images (slow; raise --time to 04:00:00 first)
# Options are passed straight to classical_adroit.py (--max-train N, --features PATH, --seed N).

set -eo pipefail

module purge
module load anaconda3/2025.6         # same version as in setup_env.sh
eval "$(conda shell.bash hook)"      # lets 'conda activate' work inside a script
conda activate ishihara-env

cd "$SLURM_SUBMIT_DIR"               # the folder sbatch was run from

echo "job $SLURM_JOB_ID on $(hostname), started $(date)"
python classical_adroit.py "$@"
echo "finished $(date); output files:"
ls -1 classical_results_$SLURM_JOB_ID.csv
