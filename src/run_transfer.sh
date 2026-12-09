#!/bin/bash
#SBATCH --job-name=mig_normal
#SBATCH --output=logs/normal_%j.out
#SBATCH --error=logs/normal_%j.err
#SBATCH --account=uit
#SBATCH --partition=normal
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4      # Tối đa 16 CPU
#SBATCH --mem=4G               # Tối đa 72 GB RAM
#SBATCH --time=72:00:00        # Tối đa 3 ngày (72:00:00)
#SBATCH --gres=gpu:2g.35gb:1


nvidia-smi -L


# ============================ Conda env ========================================
source /datastore/khoatn/miniconda3/etc/profile.d/conda.sh
conda activate KBS_SSL
cd /datastore/khoatn/Gradient_based_ES_for_Attack_MedVLM
export CUDA_MPS_PIPE_DIRECTORY=/tmp/nvidia-mps-job$SLURM_JOB_ID
export CUDA_MPS_LOG_DIRECTORY=/tmp/nvidia-mps-log-job$SLURM_JOB_ID

rm -rf $CUDA_MPS_PIPE_DIRECTORY $CUDA_MPS_LOG_DIRECTORY
mkdir -p $CUDA_MPS_PIPE_DIRECTORY $CUDA_MPS_LOG_DIRECTORY


# =========================================================
# CHẠY CODE
# =========================================================

SLEEP_SECONDS=10
TRANSFER_DIR=/datastore/hoangln/KBS/attack_results

models=(entrep)
combos=(
    "scratch ssl"
    "scratch at"
    "at scratch"
    "at ssl"
    "ssl at"
    "ssl scratch"
 
)
transforms=(post_transform pre_transform)

total_runs=16
run_id=0

for model_name in "${models[@]}"; do
    if [ "$model_name" = "medclip" ]; then
        index_path=evaluate_result/medclip_ssl_scratch_at.txt
    elif [ "$model_name" = "entrep" ]; then
        index_path=evaluate_result/entrepclip_ssl_scratch_at.txt
    else
        index_path=evaluate_result/biomedclip_ssl_scratch_at.txt

    fi

    for combo in "${combos[@]}"; do
        read -r mode_pretrained mode_pretrained_transfer <<< "$combo"

        for transform_mode in "${transforms[@]}"; do
            run_id=$((run_id + 1))
            echo "[$run_id/$total_runs] model=$model_name pretrained=$mode_pretrained transfer=$mode_pretrained_transfer mode=$transform_mode"

            python transfer_attack.py \
                --dataset_name entrep \
                --model_name "$model_name" \
                --mode_pretrained "$mode_pretrained" \
                --transfer_dir "$TRANSFER_DIR" \
                --index_path "$index_path" \
                --mode_pretrained_transfer "$mode_pretrained_transfer" \
                --mode "$transform_mode"

            if [ "$run_id" -lt "$total_runs" ]; then
                sleep "$SLEEP_SECONDS"
            fi
        done
    done
done

