#!/bin/bash
#SBATCH --job-name=apgd_attack
#SBATCH --output=logs/normal_%j.out
#SBATCH --error=logs/normal_%j.err
#SBATCH --account=uit
#SBATCH --partition=normal
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=4G
#SBATCH --time=72:00:00
#SBATCH --gres=gpu:2g.35gb:1

nvidia-smi -L

source /datastore/khoatn/miniconda3/etc/profile.d/conda.sh
conda activate KBS_SSL
cd /datastore/khoatn/Gradient_based_ES_for_Attack_MedVLM
export CUDA_MPS_PIPE_DIRECTORY=/tmp/nvidia-mps-job$SLURM_JOB_ID
export CUDA_MPS_LOG_DIRECTORY=/tmp/nvidia-mps-log-job$SLURM_JOB_ID

rm -rf $CUDA_MPS_PIPE_DIRECTORY $CUDA_MPS_LOG_DIRECTORY
mkdir -p $CUDA_MPS_PIPE_DIRECTORY $CUDA_MPS_LOG_DIRECTORY

python main_attack.py \
    --dataset_name rsna \
    --model_name biomedclip \
    --index_path evaluate_result/biomedclip_ssl_scratch_at.txt \
    --attacker_name APGD \
    --epsilon 0.03 \
    --norm linf \
    --APGD_steps 100 \
    --n_restarts 5 \
    --eot_iter 1 \
    --rho 0.75 \
    --mode post_transform \
    --mode_pretrained scratch \
    --out_dir /datastore/hoangln/KBS/attack_results \
    --seed 42

python main_attack.py \
    --dataset_name rsna \
    --model_name biomedclip \
    --index_path evaluate_result/biomedclip_ssl_scratch_at.txt \
    --attacker_name APGD \
    --epsilon 0.03 \
    --norm linf \
    --APGD_steps 100 \
    --n_restarts 5 \
    --eot_iter 1 \
    --rho 0.75 \
    --mode pre_transform \
    --mode_pretrained scratch \
    --out_dir /datastore/hoangln/KBS/attack_results \
    --seed 42
