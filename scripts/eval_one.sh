#!/bin/bash

# set -xe

#
# Runs evaluation of single cyrillic 2 latin transliteration tool on collection of datasets
#

transliterator=$1
dataset_list=$2
api=$3

script_dir=$(dirname "$0")

out_root=${script_dir}/../out
datasets_root=${script_dir}/../datasets
dataset_list_path=${datasets_root}/${dataset_list}

# resolve transliterator path from name
script_dir=$(dirname "$0")
transliterator_path=${script_dir}/translit/${transliterator}.sh

# run the script for evaluation
${script_dir}/eval_one_core.sh \
  ${transliterator_path} \
  ${transliterator} \
  ${dataset_list_path} \
  "1" \
  ${out_root} > ${out_root}/stdout_${transliterator}.txt 2> ${out_root}/stderr_${transliterator}.txt
