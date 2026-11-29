#!/bin/bash

# set -xe

#
# Runs evaluation of single cyrillic 2 latin transliteration tool on collection of datasets
#

transliterator_path=$1
transliterator_name=$2
dataset_list_path=$3
api=$4
out_root=$5

script_dir=$(dirname "$0")

data_root=$(dirname ${dataset_list_path})
tools_dir=${script_dir}/../tools
score="python3 ${tools_dir}/score.py"

run_eval=true


function eval_api1()
{
    in_dir=$1
    out_dir=$2

    # get list of all input files
    files=$(find ${in_dir} -mindepth 1 -type f -printf "%P\n")

    # ensure output dir exists and is empty
    rm -rf ${out_dir}
    mkdir -p ${out_dir}

    # transliterate all files
    for file in ${files}; do
        ${transliterator_path} ${in_dir}/${file} ${out_dir}/${file}
    done

    # failures on few random files if parallel is used
    # parallel -j +0 --will-cite "${script_dir}/translit/${trans_tool}.sh ${in_dir}/{} ${out_dir}/{}" ::: ${files}
}

function eval_api2()
{
    in_dir=$1
    out_dir=$2

    echo "${transliterator_path} ${in_dir} ${out_dir}"

    ${transliterator_path} ${in_dir} ${out_dir}
}


#
# Evaluate 1 transliterator on 1 dataset in 1 latin alphabet
#
function eval()
{
    dataset=$1
    alphabet=$2

    # get dataset root dir
    dataset_dir=${data_root}/${dataset}

    # get dataset latin transcription dir
    in_dir=${dataset_dir}/${alphabet}

    # get output dir name
    dataset_out=${out_root}/${transliterator_name}/${dataset}
    out_dir=${dataset_out}/${alphabet}
    mkdir -p ${out_dir}

    # get expected dir with expected cyrillic output
    exp_dir=${dataset_dir}/cyr

    if [ "$run_eval" == true ] ; then
        if [ "$api" == 2 ] ; then
            eval_api2 ${in_dir} ${out_dir}
        else
            eval_api1 ${in_dir} ${out_dir}
        fi
    fi

    echo "${score} dir --act ${out_dir} --exp ${exp_dir} --word-alignment ${dataset_out}/word_alignment_${alphabet}.tsv"

    ${score} dir --act ${out_dir} --exp ${exp_dir} --word-alignment ${dataset_out}/word_alignment_${alphabet}.tsv >> ${dataset_out}/results_${alphabet}.txt

    # prepare line for file with all results
    result_line=$(cat ${dataset_out}/results_${alphabet}.txt | tail -1)

    printf "${transliterator_name}\t${dataset}\t${alphabet}\t${result_line}\n" >> ${out_root}/results.tsv
}


function eval_with_time()
{
    dataset=$1
    alphabet=$2
    export TIMEFORMAT="    eval ${dataset} (${alphabet}):  "'%R seconds'
    time eval ${dataset} ${alphabet}
}

function eval_all_alphabets()
{
    dataset=$1

    eval_with_time ${dataset} "lat"
    eval_with_time ${dataset} "ascii"
    # eval_with_time ${trans_tool} ${dataset} "tanjug"
}

function eval_all_datasets_and_alphabets()
{
    echo ""
    echo "$transliterator_path"
    while read dataset_name; do
        eval_all_alphabets ${dataset_name}
    done < ${dataset_list_path}
}

# make sure that we have output dir
mkdir -p ${out_root}

# evaluate the transliterator
eval_all_datasets_and_alphabets
