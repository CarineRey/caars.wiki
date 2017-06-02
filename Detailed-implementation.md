# Implementation

[[pipeline_fig_wiki.png]]

The general structure of \amalgam\ is illustrated in the Figure above.
As input \amalgam\ requires data from three types of species: the species whose transcriptomes need to be assembled, which we call target species, the species with transcriptomes serving as reference for assembly and annotation, which we call guide species, and the species with already assembled transcriptomes added to improve the resolution of the gene trees in the pipeline, which we call helper species. 
More particularly, \amalgam\ requires MSAs corresponding to gene families containing sequences from guide and helper species, a rooted species tree with all the species, raw RNA-Seq data for the target species and the link between each target species and on the one hand with its set of guide species and on the other hand with its set of raw RNA-Seq data (Fig. \ref{fig:00} top). 
Indeed, a target species can have different kinds of RNA-Seq data (paired or single end, stranded or not).
Beside, as target species may belong to different taxonomic groups, it is therefore relevant to adapt guide species for each target species.\\

\amalgam\ is organized in two major stages. The first one aims to set up all common things required in the second stage, which is the execution in parallel of a series of steps for each gene family.
First, \amalgam\  performs a \textit{de novo} assembly using the commonly used program Trinity \citep{Grabherr2011}.
The \textit{de novo} assembled transcripts are then attributed by sequence similarity to gene families.
Secondly, independently for each gene family, \amalgam\  performs another assembly assisted by sequences from the guide species and \textit{de novo} assembled transcripts. This latter assembly is performed by our in-house software \apytram\ \citeapytram, a multi-species implementation of the TRAM \citep{Johnson2013}. Importantly \apytram\ is able to deal with several RNA-Seq samples simultaneously, which improves on the initial implementation \citep{Allen2015}.
Transcripts from both \textit{de novo} and assisted assemblies are integrated into the MSAs. 
At this step, gene families typically include redundant transcripts, which can be alternative transcripts of the same gene at the same locus, or identical transcripts that have been assembled independently by the two methods.
We remove this redundancy with a step, in which gene trees are reconstructed using a fast method (FastTree, \citep{Price2009}), and are used to merge redundant transcripts from the MSAs.
Partial sequences may be sorted out based on their alignment to their sister sequence in the tree.
Then, accurate gene trees are inferred using a phylogenetic pipeline that uses the information coming from both the alignments and the species tree \citep{Boussau2013} and identifies events of gene duplication and loss in a reconciliation step. 
Orthology and paralogy relationships are naturally deduced from the reconciled gene trees, which allows annotating the novel transcripts.
Because \amalgam\  grounds assembly and annotation on several guide-species at the same time, and not on a single one, it is robust to species-specific gene duplications or losses in the guide transcriptomes.

## 1. Prerequisites computation: draft assembly building and dispatching.

\amalgam\ needs to collect, for each gene family, bait sequences for the following assisted assembly from all target species but also from the guide species.

### 1.1 Draft assembly with Trinity.

If the user does not provide a draft assembly, it is built \textit{de novo} by \amalgam\  (Fig.\ref{fig:00}.1).
RNA-Seq data are first normalized, which means highly repetitive reads are discarded using a plugin of Trinity, \texttt{read\_normalization.pl} slightly modified to keep paired reads without mate.
This modification allows concatenating paired-end and single-end RNA-Seq data.
Then, RNA-Seq data are \textit{de novo} assembled with Trinity (default parameters) and  coding sequences (CDS) are extracted by \texttt{Transdecoder} (v3.0.1,  \texttt{-m 50} (minimal peptide length) and \texttt{--retain\_long\_orfs 150}) (\href{http://transdecoder.github.io}{http://transdecoder.github.io}).\\

### 1.2 Assignment of draft transcripts to gene families.

For each guide species, \amalgam\  builds a guide transcriptome containing all their sequences extracted from MSAs (Fig. \ref{fig:00}.2).
Transcripts from the target draft assemblies are dispatched into gene families by the following protocol.
All transcripts of a given target draft assembly are aligned using BLAST against all transcriptomes of the guide species to which it is associated. 
Then, transcripts are first associated to a given gene from one of its guide species if their BLAST score is above 90\% of the maximum score obtained for this gene. 
Finally, all transcripts from target species with an associated gene from a guide species are dispatched into the corresponding families. 
Hence, several transcripts may be attributed to one gene and included in the family. 
This multiple association is useful because several fragments of the same transcript may have been reconstructed and need to be merged at later steps of the algorithm.

## 2. Assembly refinement and annotation for each gene family

### 2.1 Assisted transcript assembly with \apytram.

RNA-Seq data are also assembled by \apytram\ (Fig.\ref{fig:00}.5, Fig. \ref{apytram}).

With this method, transcript assembly is made independently for each gene family based on reads likely to come from genes belonging to that family.
Those reads are selected using BLAST \citep{Camacho2009}. As BLAST requires a lot of time to search big databases, we first reduce the size of read databases.
For this reason, \texttt{CD-Hit-overlap}~\citep{Fu2012} is first used to cluster overlapping RNA-Seq reads and select one representative sequence per cluster, thus reducing  the number of reads by 90\%. Then, representative reads from each cluster are formatted in a BLAST database (Fig.\ref{fig:00}.4).

Bait sequences previously collected (Fig.\ref{fig:00}.3) are used to engage the iterative process of the assisted assembly. One iteration contains three steps: (step 1) align the bait sequence(s) on the reads database; (step 2) keep the reads that align with the bait sequence(s) (\texttt{evalue $\leqslant 1e^{-10}$}); retrieve reads coming from the same \texttt{CD-Hit-overlap} cluster (and their mates for paired RNA-Seq data); (step 3) \textit{de novo} assemble those reads into transcripts. If transcripts are longer than the previous alignment, they are used as new bait sequence(s) for the next iteration, otherwise the iterative process ends.
\apytram\ benefits from paired-end libraries but can also work with single-end data.

The transcripts returned by \apytram\ are then parsed by \texttt{Transdecoder} (\href{http://transdecoder.github.io}{http://transdecoder.github.io}) (v3.0.1, \texttt{-m 20} (minimal peptide length) \texttt{--single\_best\_orf -S} (only plus strand) \texttt{--retain\_long\_orfs 150}) to extract CDSs.\\

### 2.2 Assignment of assembled transcripts to gene families.

Just like CDSs assembled from the draft assembly, all \apytram\ CDSs are aligned using BLAST against the transcriptomes of their associated guide species (\texttt{evalue $\leqslant 1e^{-3}$}).
Although it may seem superfluous, this step is necessary for CDSs built by \apytram\ because \apytram\ may reconstruct distant paralogs or transcripts that only share a domain with the gene family whose sequences were initially used as bait. 
We check that the gene from the guide species corresponding to the best hit of each transcript reconstructed by \apytram\ belongs to the family that was used to reconstruct this transcript.
If it does not, the transcript is removed. 
In most cases, our rules ensure that distant homologs are not included in the family.\\

### 2.3 Removing the redundancy in the set of predicted coding sequences

In many cases, CDSs reconstructed by both assembly methods may be identical.
In other cases, the reconstructed CDSs may correspond to distinct fragments of the same gene, or different splice variants. 
We chose to remove all those types of redundancy.
%Amalgam must then remove redundancy contained in CDS reconstructed by both assembly methods.
For this, CDSs from both assembly methods are added to the MSA identified at the previous step and aligned using \texttt{Mafft} \citep{Katoh2014} (Fig.\ref{fig:00}.6).
Here a new iterative process is started.
First the MSA is used to infer a phylogenetic tree with \texttt{FastTree} \citep{Price2009} with the \texttt{-gtr} option.
Second, \amalgam\  merges sequences in the MSA if they are monophyletic in the gene tree using \texttt{Phylomerge} \citephylomerge. 
Phylomerge can rearrange the gene tree (option \texttt{rearrangeTree=True}) on branches that are not supported with a high support value (option \texttt{bootstrap=0.8}) to group sequences coming from the same species into monophyletic groups. 
Then it merges those sequences together (options \texttt{method=merge deletion=taxon}).
The process consisting of inferring the tree and merging monophyletic transcripts from the same species is repeated on the new MSA with merged sequences until no new merges occur.
At the end of this step, for each gene family, there is a MSA and a gene tree with CDSs from all species, but where redundancy has been removed (Fig.~\ref{fig:00}.8).\\

### 2.4 Removing partial predicted sequences

To remove partial predicted sequences introduced by \amalgam\  in gene families, the user can use the \texttt{--mpast} option. 
All sequences with a percentage of alignment on its closest helper or guide sequence under this threshold are discarded.
The percentage of alignment is calculated by the number of aligned position in the gene family alignment shared by both sequences compared to the length of the helper or guide sequence.
To avoid discarding \amalgam\ sequences due to the bad quality of a guide or helper sequence (sequences from public database can be partial and misaligned in the family alignment), two of the closest guide or helper sequences are tested before rejecting an \amalgam\  sequence.\\
### 2.5 Reconciling the gene tree with the species tree

For each gene family, we improve the gene tree by taking into account the species tree using first profileNJ \citep{Noutahi2016} (--seuil 1) and then Phyldog \citep{Boussau2013} to calculate likelihood and orthologous relationships. The option --refinetree enables refinement of the gene tree topology using Phyldog after ProfileNJ (Fig.\ref{fig:00}.9).

Importantly Phyldog outputs predictions of orthologous and paralogous relationships between genes.\\


## 3. Implementation details
\amalgam\  is written in the Python programming language for all intermediary steps and in the OCaml language for the main program orchestrating all computational steps. This program relies on \texttt{bistro} \citebistro, an OCaml library that manages dependencies between steps, distributed computation and recovery upon error.
Recovery upon error (also known as resume-on-failure ability) is an important feature in pipelines that can take several days \citep{Leipzig2016}.
For ease of deployment, users do not need to install all external dependencies as they can rely on a dedicated docker image available on DockerHub called \textit{carinerey/amalgam}.


## 4. References