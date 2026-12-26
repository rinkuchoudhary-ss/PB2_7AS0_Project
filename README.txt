Project 6 - complete data package
=================================

Target      : Influenza A PB2 cap-binding domain, PDB 7AS0
Prepared    : 26 December 2026
Organisation: one folder per workflow stage, each with Input\ and Output\.

Compound naming
---------------
The raw data folders use the PGMG design identifiers assigned during
generation. The project report uses the IPG report names. The two are
equivalent:

  design id    report name   role
  21G          21G           7AS0 native co-crystal ligand, pimodivir (VX-787)
  PG1529       IPG1          selected candidate 1  (SilicoDock rank 10 of 17)
  PG18547      IPG2          selected candidate 2  (SilicoDock rank  1 of 17)
  PG20824      IPG3          selected candidate 3  (SilicoDock rank  3 of 17)
  PG26660      IPG4          selected candidate 4  (SilicoDock rank 16 of 17)
  PG30405      IPG5          selected candidate 5  (SilicoDock rank 17 of 17)

SilicoXplore tools used
-----------------------
  MolConv        structure format conversion and preparation
  LigandLock     pose generation and virtual screening (AutoDock Vina engine)
  SilicoTox      toxicity classification
  ANTS Docking   virtual screening (ChemPLP scoring function)
  SilicoDock     pose regeneration and final ranking
  BindingInspect protein-ligand interaction profiling (PLIP v3.0.0)

External packages used
----------------------
  PGMG           pharmacophore-conditioned de novo generation
  PharmacoNet    pocket pharmacophore model and fit scoring
  ADMET-AI       ADMET property prediction
  DeepCoy        property-matched decoy generation
  ChEMBL         PB2 actives for the decoy benchmark and the reference scores
  RDKit          descriptors, 2D depictions, pharmacophore feature perception
  PDBFixer       repair of 13 residues with missing heavy atoms
  GROMACS 2024.3 molecular dynamics (CHARMM36 / TIP3P)
  gmx_MMPBSA     MM/GBSA end-point binding free energy
  gmx bar        Bennett acceptance ratio for the alchemical calculations
  LigRMSD        symmetry-aware RMSD for the self-docking check

Folder map
----------
  01_Target_Preparation       7AS0 cleaning, ligand extraction, grid box
  02_LigandLock_SelfDocking   redocking of 21G and RMSD validation (0.50 A)
  03_Decoy_Validation_DeepCoy DeepCoy benchmark, ROC / PR enrichment
  04_Pharmacophore_PGMG       pharmacophore hypotheses, 32,460 generated designs
  05_PharmkAI_ADMET           ADMET prediction and property filter, 9,896 kept
  06_SilicoTox                toxicity classification, 8,895 Low concern kept
  07_PharmacoNet_Screening    pocket pharmacophore scoring, 1,119 kept
  08_LigandLock_Screening     Vina screen of the 1,117 that docked
  09_ANTS_Docking             ChemPLP screen of the same 1,117
  10_Consensus_Selection      intersection of the two top-100 lists, 17 kept
  11_SilicoDock               pose regeneration and scoring of the 17 plus 21G
  12_Top5_Selection           final five compounds, 2D and pharmacophore figures
  13_BindingInspect           interaction profiles of the top 5 plus 21G
  14_Molecular_Dynamics       6 systems x 2 replicates, setup and analysis
  15_MMGBSA                   end-point binding free energies
  16_FEP                      alchemical van der Waals decoupling
  17_Report                   the Word report and its PDF

Notes
-----
* "Input" holds what was fed into that stage; "Output" holds what the stage
  produced. Where a stage's input is simply the previous stage's output, that
  file is duplicated into the Input folder so each stage stands alone.
* This package is sized for GitHub: no single file reaches 100 MB.
  To keep it there, the bulky stages are shipped as zip archives rather than
  as expanded directories. Where the original project folder held both an
  archive and its unpacked copy, only the archive is here.
* Two stages are shipped compressed because of their size in the source:
    06_SilicoTox\Output\XGBoost_silicotox_report.html.zip   233 MB -> 29 MB
    07_PharmacoNet_Screening\Input\library.zip              204 MB -> 35 MB
* The per-compound folders under the source md\input (01_PG18547 and so on)
  duplicated the R1 trees already present in MD_GPU, so only their ligand
  parameter files are kept, under 14_Molecular_Dynamics\Input\ligand_parameters.
* No file required splitting in this package, so there are no .partNN files.
* The raw ChEMBL bioactivity exports that produced the 83 PB2 actives are in
  03_Decoy_Validation_DeepCoy\Input\chembl_raw_export\ under the opaque
  filenames ChEMBL assigns to a download; see the README there.
* The Python scripts used to prepare inputs and to draw the figures are not
  published with this package; only their inputs and outputs are. Every number
  and figure in the report can therefore be traced through the data files
  alone.
