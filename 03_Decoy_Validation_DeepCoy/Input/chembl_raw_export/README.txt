Raw ChEMBL bioactivity exports for Influenza A PB2
==================================================

Target: CHEMBL3317339, Polymerase basic protein 2

Two exports were downloaded from the ChEMBL web interface and merged:

  DOWNLOAD--W-Ue...csv   56 rows   binding assays (Kd, IC50)
  DOWNLOAD-963212...csv  33 rows   cell-based assays (EC50)

The filenames are the opaque identifiers ChEMBL assigns to a download and
carry no meaning; they are kept as downloaded so the export can be traced.
Semicolon-separated, quoted fields.

Merging and de-duplication by canonical SMILES gives the 83 unique actives in
..\actives_PB2.smi and ..\actives_PB2.csv. Those 83 are used twice in this
campaign:

  * as the actives of the DeepCoy decoy benchmark (this stage)
  * as the reference score distribution for the PharmacoNet threshold
    (stage 07), where they span 53.805 to 430.437 with a median of 268.946
