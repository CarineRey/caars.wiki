#! /bin/bash
set -euo pipefail

function docker_prep_data_cmd { echo "docker run --rm -e LOCAL_USER_ID=`id -u $USER`  -v $SHARED_DIR:$SHARED_DIR -e CWD=`pwd` carinerey/caars_tuto_prep_data "
}
function docker_caars_cmd { echo "docker run --rm -e LOCAL_USER_ID=`id -u $USER`  -v $SHARED_DIR:$SHARED_DIR -e CWD=`pwd` carinerey/$DOCKER_caars "
}


echo "docker_prep_data_cmd" `docker_prep_data_cmd`
echo "docker_caars_cmd" `docker_caars_cmd`



export DATA_DIR=$SHARED_DIR/data/    # create a variable DATA_DIR which contains the path to all input data
mkdir -p $DATA_DIR

# download data
cd $DATA_DIR
mkdir -p rna_seq
for SRR in SRR636918 SRR636917 SRR636916
do
## Download a subset of the archive $SRR
`docker_prep_data_cmd`  fastq-dump --split-files -O rna_seq  --defline-seq  "@\$ac_\$si/\$ri" --defline-qual "+" -M 51 -X 100000 -N 133000 $SRR
done

cd $DATA_DIR
cat rna_seq/SRR*_1.fastq > rna_seq/Mus_musculus_1.fq
cat rna_seq/SRR*_2.fastq > rna_seq/Mus_musculus_2.fq

cd $DATA_DIR
`docker_prep_data_cmd`  wget https://raw.githubusercontent.com/wiki/CarineRey/caars/data/sample_sheet.tsv

export SCRIPTS_DIR=$SHARED_DIR/scripts/
mkdir -p $SCRIPTS_DIR
cd $SCRIPTS_DIR
`docker_prep_data_cmd`  wget https://raw.githubusercontent.com/wiki/CarineRey/caars/src/Get_MSAs_EnsemblCompara.pl

# To get given families
cd $DATA_DIR

`docker_prep_data_cmd`  perl $SCRIPTS_DIR/Get_MSAs_EnsemblCompara.pl -s "Dasypus_novemcinctus,Loxodonta_africana,Sus_scrofa,Ovis_aries,Myotis_lucifugus,Felis_catus,Mustela_putorius_furo,Otolemur_garnettii,Callithrix_jacchus,Homo_sapiens,Oryctolagus_cuniculus,Cavia_porcellus,Ictidomys_tridecemlineatus"  -f ENSGT00550000074800,ENSGT00550000074846,ENSGT00870000136549  -g "Homo_sapiens" -o $DATA_DIR

cd $DATA_DIR
`docker_prep_data_cmd`  wget https://raw.githubusercontent.com/wiki/CarineRey/caars/data/species.tree

export RUN_DIR=$SHARED_DIR/CAARS_dir
export OUT_DIR=$SHARED_DIR/CAARS_dir/output
mkdir -p $RUN_DIR $OUT_DIR
cd $RUN_DIR

`docker_caars_cmd` caars  --outdir $OUT_DIR --sample-sheet $DATA_DIR/sample_sheet.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --just-parse-input
`docker_caars_cmd` caars  --outdir $OUT_DIR --sample-sheet $DATA_DIR/sample_sheet.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --mpast 50

file=$OUT_DIR/assembly_results_only_seq/CAARS_sequences.seq2sp2fam.txt
if [ -s "$file" ]
then
    l="`wc -l < $file`"
    if [ "$l" -gt "1" ]
    then
        echo "$file has some data."
    else
        echo "$file has no data."
        exit 1
    fi
else
    echo "$file is empty."
    exit 1
fi

#export OUT_DIR=$SHARED_DIR/CAARS_dir/output2
#mkdir -p $OUT_DIR
#cd $DATA_DIR
#`docker_caars_cmd` wget https://raw.githubusercontent.com/wiki/CarineRey/caars/data/draft_transcriptome.fa
#`docker_caars_cmd` wget https://raw.githubusercontent.com/wiki/CarineRey/caars/data/sample_sheet.only_draft_transcriptome.tsv
#cd $RUN_DIR
#`docker_caars_cmd` caars --outdir $OUT_DIR/only_draft_transcriptome --sample-sheet $DATA_DIR/sample_sheet.only_draft_transcriptome.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --mpast 50 
#
#file=$OUT_DIR/only_draft_transcriptome/assembly_results_only_seq/CAARS_sequences.seq2sp2fam.txt
#if [ -s "$file" ]
#then
#    l="`wc -l < $file`"
#    if [ "$l" -gt "1" ]
#    then
#        echo "$file has some data."
#    else
#        echo "$file has no data."
#        exit 1
#    fi
#else
#    echo "$file is empty."
#    exit 1
#fi
#
#cd $DATA_DIR
#`docker_caars_cmd` wget https://raw.githubusercontent.com/wiki/CarineRey/caars/data/draft_transcriptome.fa
#`docker_caars_cmd` wget https://raw.githubusercontent.com/wiki/CarineRey/caars/data/sample_sheet.with_draft_transcriptome.tsv
#cd $RUN_DIR
#`docker_caars_cmd` caars --outdir $OUT_DIR/with_draft_transcriptomes --sample-sheet $DATA_DIR/sample_sheet.with_draft_transcriptome.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --mpast 50
#
#file=$OUT_DIR/with_draft_transcriptomes/assembly_results_only_seq/CAARS_sequences.seq2sp2fam.txt
#if [ -s "$file" ]
#then
#    l="`wc -l < $file`"
#    if [ "$l" -gt "1" ]
#    then
#        echo "$file has some data."
#    else
#        echo "$file has no data."
#        exit 1
#    fi
#else
#    echo "$file is empty."
#    exit 1
#fi
#
#cd $DATA_DIR
#`docker_caars_cmd` wget https://raw.githubusercontent.com/wiki/CarineRey/caars/data/sample_sheet.only_assisted.tsv
#cd $RUN_DIR
#`docker_caars_cmd` caars --outdir $OUT_DIR/only_assisted --sample-sheet $DATA_DIR/sample_sheet.only_assisted.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5 --mpast 50
#
#file=$OUT_DIR/only_assisted/assembly_results_only_seq/CAARS_sequences.seq2sp2fam.txt
#if [ -s "$file" ]
#then
#    l="`wc -l < $file`"
#    if [ "$l" -gt "1" ]
#    then
#        echo "$file has some data."
#    else
#        echo "$file has no data."
#        exit 1
#    fi
#else
#    echo "$file is empty."
#    exit 1
#fi
#
#cd $DATA_DIR
#`docker_caars_cmd` wget https://raw.githubusercontent.com/wiki/CarineRey/caars/data/sample_sheet.nornaseq.tsv
#cd $RUN_DIR
#`docker_caars_cmd` caars --outdir $OUT_DIR/nornaseq --sample-sheet $DATA_DIR/sample_sheet.nornaseq.tsv --species-tree $DATA_DIR/species.tree --alignment-dir $DATA_DIR/MSA --seq2sp-dir $DATA_DIR/Seq2SpTable --np 2 --memory 5
#
#file=$OUT_DIR/nornaseq/all_fam.orthologs.tsv
#if [ -s "$file" ]
#then
#    l="`wc -l < $file`"
#    if [ "$l" -gt "1" ]
#    then
#        echo "$file has some data."
#    else
#        echo "$file has no data."
#        exit 1
#    fi
#else
#    echo "$file is empty."
#    exit 1
#fi
#
