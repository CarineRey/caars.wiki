# Implementation

![](https://github.com/CarineRey/amalgam/wiki/pipeline_fig_wiki.png | width=100)


----
**Figure 1: Amalgam overview.**


Representation of the major steps of Amalgam:

* Steps 1-4 group prerequisite computations.

    1. If no draft transcriptome is given in input, RNA-Seq data are _de novo_ assembled into coding sequences and coding sequences are parsed to remove 5' and 3' UTR.
    2. Transcriptomes from guide species are extracted from input MSAs to form guide transcriptomes.
    3. Transcripts from the draft transcriptome are associated to the corresponding gene families by best hit using guide transcriptomes as reference.
    
* Steps 5-10 group computation made for each family:

    4. RNA-Seq reads are clustered and formated in a database.
    5. Transcripts are assembled again with an assisted and iterative method (Apytram). At the first iteration, genes from the guide species and target transcripts from the draft transcriptome corresponding to this family are used as bait sequences to fish reads in the reads database. Mate reads are used to enlarge this batch of reads. Reads are then _de novo_ assembled, and a new iteration can begin with the reconstructed sequences as baits. 
    6. Coding sequences from both assemblies are added to the existing gene family alignments.
    7. A primary gene tree is obtained for the family.
    8. Redundancy is removed by merging sequences from the same species when appropriate. Then, sequences (from target species) with a low alignment on their sister sequences (from guide or helper species) can be discarded (Not shown). A gene tree is calculated again to take into account potential changes.
    9. The species tree and the gene family tree are used jointly to infer a more likely tree (reconciled tree) placing gene losses and duplications along the gene family tree.

----

The general structure of Amalgam is illustrated in the Figure above.
As input Amalgam requires data from three types of species: the species whose transcriptomes need to be assembled, which we call target species, the species with transcriptomes serving as reference for assembly and annotation, which we call guide species, and the species with already assembled transcriptomes added to improve the resolution of the gene trees in the pipeline, which we call helper species. 
More particularly, Amalgam requires MSAs corresponding to gene families containing sequences from guide and helper species, a rooted species tree with all the species, raw RNA-Seq data for the target species and the link between each target species and on the one hand with its set of guide species and on the other hand with its set of raw RNA-Seq data (Fig. \ref{fig:00} top). 
Indeed, a target species can have different kinds of RNA-Seq data (paired or single end, stranded or not).
Beside, as target species may belong to different taxonomic groups, it is therefore relevant to adapt guide species for each target species.\\

Amalgam is organized in two major stages. The first one aims to set up all common things required in the second stage, which is the execution in parallel of a series of steps for each gene family.
First, Amalgam  performs a _de novo_ assembly using the commonly used program Trinity (Grabherr et al., 2011).
The _de novo_ assembled transcripts are then attributed by sequence similarity to gene families.
Secondly, independently for each gene family, Amalgam  performs another assembly assisted by sequences from the guide species and _de novo_ assembled transcripts. This latter assembly is performed by our in-house software Apytram (Rey et al., 2017) (https://github.com/Carinerey/apytram) , a multi-species implementation of the TRAM (Johnson et al., 2013). Importantly Apytram is able to deal with several RNA-Seq samples simultaneously, which improves on the initial implementation (Allen et al. 2015).
Transcripts from both _de novo_ and assisted assemblies are integrated into the MSAs. 
At this step, gene families typically include redundant transcripts, which can be alternative transcripts of the same gene at the same locus, or identical transcripts that have been assembled independently by the two methods.
We remove this redundancy with a step, in which gene trees are reconstructed using a fast method (FastTree, (Price et al., 2009)), and are used to merge redundant transcripts from the MSAs.
Partial sequences may be sorted out based on their alignment to their sister sequence in the tree.
Then, accurate gene trees are inferred using a phylogenetic pipeline that uses the information coming from both the alignments and the species tree (Boussau et al., 2013) and identifies events of gene duplication and loss in a reconciliation step. 
Orthology and paralogy relationships are naturally deduced from the reconciled gene trees, which allows annotating the novel transcripts.
Because Amalgam  grounds assembly and annotation on several guide-species at the same time, and not on a single one, it is robust to species-specific gene duplications or losses in the guide transcriptomes.

## 1. Prerequisites computation: draft assembly building and dispatching.

Amalgam needs to collect, for each gene family, bait sequences for the following assisted assembly from all target species but also from the guide species.

### 1.1 Draft assembly with Trinity.

If the user does not provide a draft assembly, it is built _de novo_ by Amalgam  (Fig1.1).
RNA-Seq data are first normalized, which means highly repetitive reads are discarded using a plugin of Trinity, `read\_normalization.pl` slightly modified to keep paired reads without mate.
This modification allows concatenating paired-end and single-end RNA-Seq data.
Then, RNA-Seq data are _de novo_ assembled with Trinity (default parameters) and  coding sequences (CDS) are extracted by \texttt{Transdecoder} (v3.0.1,  `-m 50` (minimal peptide length) and `--retain\_long\_orfs 150`) (http://transdecoder.github.io).

### 1.2 Assignment of draft transcripts to gene families.

For each guide species, Amalgam  builds a guide transcriptome containing all their sequences extracted from MSAs (Fig. \ref{fig:00}.2).
Transcripts from the target draft assemblies are dispatched into gene families by the following protocol.
All transcripts of a given target draft assembly are aligned using BLAST against all transcriptomes of the guide species to which it is associated. 
Then, transcripts are first associated to a given gene from one of its guide species if their BLAST score is above 90\% of the maximum score obtained for this gene. 
Finally, all transcripts from target species with an associated gene from a guide species are dispatched into the corresponding families. 
Hence, several transcripts may be attributed to one gene and included in the family. 
This multiple association is useful because several fragments of the same transcript may have been reconstructed and need to be merged at later steps of the algorithm.

## 2. Assembly refinement and annotation for each gene family

### 2.1 Assisted transcript assembly with Apytram.

RNA-Seq data are also assembled by Apytram (Fig 1.5).

With this method, transcript assembly is made independently for each gene family based on reads likely to come from genes belonging to that family.
Those reads are selected using BLAST (Camacho et al., 2009). As BLAST requires a lot of time to search big databases, we first reduce the size of read databases.
For this reason, `CD-Hit-overlap`~(Fu et al., 2012) is first used to cluster overlapping RNA-Seq reads and select one representative sequence per cluster, thus reducing  the number of reads by 90\%. Then, representative reads from each cluster are formatted in a BLAST database (Fig1.4).

Bait sequences previously collected (Fig1.3) are used to engage the iterative process of the assisted assembly. One iteration contains three steps: (step 1) align the bait sequence(s) on the reads database; (step 2) keep the reads that align with the bait sequence(s) (`evalue < 1e-10`); retrieve reads coming from the same `CD-Hit-overlap` cluster (and their mates for paired RNA-Seq data); (step 3) _de novo_ assemble those reads into transcripts. If transcripts are longer than the previous alignment, they are used as new bait sequence(s) for the next iteration, otherwise the iterative process ends.
Apytram benefits from paired-end libraries but can also work with single-end data.

The transcripts returned by Apytram are then parsed by `Transdecoder` (http://transdecoder.github.io) (v3.0.1, `-m 20` (minimal peptide length) `--single\_best\_orf -S` (only plus strand) `--retain\_long\_orfs 150`) to extract CDSs.\\

### 2.2 Assignment of assembled transcripts to gene families.

Just like CDSs assembled from the draft assembly, all Apytram CDSs are aligned using BLAST against the transcriptomes of their associated guide species (`evalue <= 1e-3`).
Although it may seem superfluous, this step is necessary for CDSs built by Apytram because Apytram may reconstruct distant paralogs or transcripts that only share a domain with the gene family whose sequences were initially used as bait. 
We check that the gene from the guide species corresponding to the best hit of each transcript reconstructed by Apytram belongs to the family that was used to reconstruct this transcript.
If it does not, the transcript is removed. 
In most cases, our rules ensure that distant homologs are not included in the family.\\

### 2.3 Removing the redundancy in the set of predicted coding sequences

In many cases, CDSs reconstructed by both assembly methods may be identical.
In other cases, the reconstructed CDSs may correspond to distinct fragments of the same gene, or different splice variants. 
We chose to remove all those types of redundancy.
%Amalgam must then remove redundancy contained in CDS reconstructed by both assembly methods.
For this, CDSs from both assembly methods are added to the MSA identified at the previous step and aligned using `Mafft` (Katoh et al., 2014) (Fig1.6).
Here a new iterative process is started.
First the MSA is used to infer a phylogenetic tree with `FastTree` (Price et al., 2009) with the `-gtr` option.
Second, Amalgam  merges sequences in the MSA if they are monophyletic in the gene tree using `Phylomerge` (Boussau, 2017) (https://github.com/Boussau/phylomerge). 
Phylomerge can rearrange the gene tree (option `rearrangeTree=True`) on branches that are not supported with a high support value (option \texttt{bootstrap=0.8}) to group sequences coming from the same species into monophyletic groups. 
Then it merges those sequences together (options `method=merge deletion=taxon`).
The process consisting of inferring the tree and merging monophyletic transcripts from the same species is repeated on the new MSA with merged sequences until no new merges occur.
At the end of this step, for each gene family, there is a MSA and a gene tree with CDSs from all species, but where redundancy has been removed (Fig.~\ref{fig:00}.8).\\

### 2.4 Removing partial predicted sequences

To remove partial predicted sequences introduced by Amalgam  in gene families, the user can use the `--mpast` option. 
All sequences with a percentage of alignment on its closest helper or guide sequence under this threshold are discarded.
The percentage of alignment is calculated by the number of aligned position in the gene family alignment shared by both sequences compared to the length of the helper or guide sequence.
To avoid discarding Amalgam sequences due to the bad quality of a guide or helper sequence (sequences from public database can be partial and misaligned in the family alignment), two of the closest guide or helper sequences are tested before rejecting an Amalgam  sequence.\\
### 2.5 Reconciling the gene tree with the species tree

For each gene family, we improve the gene tree by taking into account the species tree using first profileNJ (Noutahi, 2016) (--seuil 1) and then Phyldog (Boussau et al., 2013) to calculate likelihood and orthologous relationships. The option --refinetree enables refinement of the gene tree topology using Phyldog after ProfileNJ (Fig1.9).

Importantly Phyldog outputs predictions of orthologous and paralogous relationships between genes.\\


## 3. Implementation details
Amalgam  is written in the Python programming language for all intermediary steps and in the OCaml language for the main program orchestrating all computational steps. This program relies on `bistro` \citebistro, an OCaml library that manages dependencies between steps, distributed computation and recovery upon error.
Recovery upon error (also known as resume-on-failure ability) is an important feature in pipelines that can take several days (Leipzig, 2016).
For ease of deployment, users do not need to install all external dependencies as they can rely on a dedicated docker image available on DockerHub called `carinerey/amalgam`.


## 4. References

* Allen et al., 2015
    > Allen, J. M. et al. (2015). aTRAM - automated target restricted assembly method: a fast method for assembling loci across divergent taxa from next-generation sequencing data. BMC bioinformatics, 16(1), 98.
* Boussau et al., 2013
    > Boussau, B. et al. (2013). Genome-scale coestimation of species and gene trees.
Genome Research, 23(2), 323–330.
* Boussau, 2017 
     > Phylomerge (https://github.com/Boussau/phylomerge)
* Camacho et al., 2009
    > Camacho, C. et al. (2009). BLAST+: architecture and applications. BMC bioinformatics, 10, 421.
* Fu et al., 2012
    > Fu, L. et al. (2012). CD-HIT: accelerated for clustering the next-generation sequencing data. Bioinformatics, 28(23), 3150–3152.
* Grabherr et al., 2011
    > Grabherr, M. G. et al. (2011). Full-length transcriptome assembly from RNA-Seq data without a reference genome. Nature biotechnology, 29(7), 644–52.
* Johnson et al., 2013
    > Johnson, K. P. et al. (2013). Next-generation phylogenomics using a Target Restricted Assembly Method. Molecular Phylogenetics and Evolution, 66(1), 417–422.
* Leipzig, 2016
    > Leipzig, J. (2016). A review of bioinformatic pipeline frameworks. Briefings in bioinformatics.
* Katoh et al., 2014
    > Katoh, K. and Standley, D. M. (2014). MAFFT: Iterative refinement and additional methods. Methods in Molecular Biology, 1079, 131–146.
* Noutahi et al., 2016
    > Noutahi, E. et al. (2016). Efficient gene tree correction guided by genome evolution. PLoS ONE, 11(8).
* Price et al, 2009
    > Price, M. N. et al. (2009). Fasttree: Computing large minimum evolution trees with profiles instead of a distance matrix. Molecular Biology and Evolution, 26(7), 1641–1650.
* Rey et al, 2017
    > Rey, C. et al. (2017). Carinerey/apytram: apytram v1.1, doi:10.5281/zenodo.804416. (https://github.com/Carinerey/apytram)
