15_MMGBSA - Input
=================

gmx_MMPBSA 1.7.1 was run directly against the trajectories, topologies and
index files of stage 14, so this stage has no separate input deck.

Settings used
-------------
  model        generalised Born
  SASA         LCPO
  frames       2,000 per replicate
  temperature  298.15 K
  receptor     residues 1-162
  ligand       residue 163 (LIG)

The corresponding inputs are in:

  ..\..\14_Molecular_Dynamics\Input\MD_GPU\<system>_<replicate>.zip
      topology (topol.top), index (index.ndx), run input (.tpr)
  ..\..\14_Molecular_Dynamics\Input\ligand_parameters\
      per-compound ligand parameter files

Results are in ..\Output, one folder per replicate, each holding
FINAL_RESULTS_MMPBSA.dat (the term-by-term summary) and
FINAL_RESULTS_MMPBSA.csv (the per-frame decomposition).

The parsed summaries, plots and the ranking table produced from these files
are in ..\..\14_Molecular_Dynamics\Output\MD_plots_R1_R2\ as
MMGBSA_summary.csv, MMGBSA_totals.csv, MMGBSA_total.png and
MMGBSA_components.png.
