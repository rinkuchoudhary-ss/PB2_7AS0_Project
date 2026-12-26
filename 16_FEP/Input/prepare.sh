
#!/bin/bash

set -euo pipefail

# ==========================================================
# GROMACS Protein-Ligand Preparation Automation
# Input:
#   protein.pdb
#   lig.pdb
#   lig.itp
#   ions.mdp
#
# Output:
#   processed.pdb
#   topol.top
#   newbox.pdb
#   solv.pdb
#   ions.tpr
#   solv_ions.gro
# ==========================================================

GMX="gmx"

PROTEIN="protein.pdb"
LIGAND="lig.pdb"
LIG_ITP="lig.itp"
IONS_MDP="ions.mdp"
WATER="spc216.gro"

echo "=========================================="
echo " Protein-Ligand Preparation Started"
echo "=========================================="

# ---------------- CHECK INPUT FILES ----------------

for file in "$PROTEIN" "$LIGAND" "$LIG_ITP" "$IONS_MDP"; do
    if [[ ! -f "$file" ]]; then
        echo "ERROR: Missing file: $file"
        exit 1
    fi
done

if ! command -v "$GMX" >/dev/null 2>&1; then
    echo "ERROR: GROMACS executable $GMX not found."
    exit 1
fi

# ---------------- STEP 1: PDB2GMX ----------------

echo ""
echo "[1/6] Running pdb2gmx..."

$GMX pdb2gmx \
    -f "$PROTEIN" \
    -o processed.pdb \
    -p topol.top \
    -water tip3p \
    -ignh

echo "pdb2gmx completed."

# ---------------- STEP 2: INSERT LIGAND ----------------

echo ""
echo "[2/6] Inserting ligand into processed.pdb..."

python3 <<'PYTHON'

protein_file = "processed.pdb"
ligand_file = "lig.pdb"

with open(protein_file) as f:
    protein_lines = f.readlines()

with open(ligand_file) as f:
    ligand_lines = f.readlines()

# Extract all ligand atom records and TER
ligand_records = [
    line for line in ligand_lines
    if line.startswith(("ATOM  ", "HETATM", "TER"))
]

if not ligand_records:
    raise SystemExit("ERROR: No ligand records found in lig.pdb")

if not any(line.startswith("TER") for line in ligand_records):
    raise SystemExit("ERROR: TER record missing from lig.pdb")

# Locate protein TER
protein_ter_index = next(
    (i for i, line in enumerate(protein_lines)
     if line.startswith("TER")),
    None
)

if protein_ter_index is None:
    raise SystemExit("ERROR: Protein TER record not found.")

# Remove original protein TER
protein_lines.pop(protein_ter_index)

# Insert ligand atoms and ligand TER before original protein TER
combined = (
    protein_lines[:protein_ter_index]
    + ligand_records
    + protein_lines[protein_ter_index:]
)

# Renumber ATOM/HETATM serial numbers
serial = 1
final_lines = []

for line in combined:
    if line.startswith(("ATOM  ", "HETATM")):
        line = line[:6] + f"{serial:5d}" + line[11:]
        serial += 1

    final_lines.append(line)

# Write final PDB
with open(protein_file, "w") as f:
    f.writelines(final_lines)

print("Ligand inserted successfully.")
print("Ligand TER retained.")
print("Original protein TER removed.")

PYTHON

# ---------------- STEP 3: UPDATE TOPOLOGY ----------------

echo ""
echo "[3/6] Updating topol.top..."

python3 <<'PYTHON'

import re

topology_file = "topol.top"

with open(topology_file) as f:
    lines = f.readlines()

# Add ligand topology include after forcefield.itp
include_line = '#include "lig.itp"\n'

if not any(
    re.match(r'^\s*#include\s+["<]lig\.itp[">]', line, re.I)
    for line in lines
):
    ff_index = next(
        (i for i, line in enumerate(lines)
         if re.search(r'#include.*forcefield\.itp', line, re.I)),
        None
    )

    if ff_index is None:
        raise SystemExit("ERROR: forcefield.itp include not found.")

    lines.insert(ff_index + 1, include_line)

# Find molecules section
molecules_index = next(
    (i for i, line in enumerate(lines)
     if re.match(r'^\s*\[\s*molecules\s*\]', line, re.I)),
    None
)

if molecules_index is None:
    raise SystemExit("ERROR: [ molecules ] section not found.")

# Add ligand molecule
ligand_exists = any(
    re.match(r'^\s*lig\s+1\s*(?:;.*)?$', line, re.I)
    for line in lines[molecules_index + 1:]
)

if not ligand_exists:
    lines.append("lig                 1\n")

with open(topology_file, "w") as f:
    f.writelines(lines)

print("lig.itp included.")
print("Ligand added to molecules section.")

PYTHON

# ---------------- STEP 4: CREATE BOX ----------------

echo ""
echo "[4/6] Creating cubic box..."

$GMX editconf \
    -f processed.pdb \
    -o newbox.pdb \
    -bt cubic \
    -d 1.0

# ---------------- STEP 5: SOLVATE ----------------

echo ""
echo "[5/6] Solvating complex..."

$GMX solvate \
    -cp newbox.pdb \
    -cs "$WATER" \
    -p topol.top \
    -o solv.pdb

# ---------------- STEP 6: GENERATE IONS ----------------

echo ""
echo "[6/6] Preparing ions..."

$GMX grompp \
    -f "$IONS_MDP" \
    -c solv.pdb \
    -p topol.top \
    -o ions.tpr

echo ""
echo "Adding ions and neutralizing..."

$GMX genion \
    -s ions.tpr \
    -o solv_ions.gro \
    -p topol.top \
    -pname NA \
    -nname CL \
    -neutral \
    <<< "SOL"

# ---------------- COMPLETED ----------------

echo ""
echo "=========================================="
echo " PREPARATION COMPLETED SUCCESSFULLY"
echo "=========================================="

echo ""
echo "Generated files:"
echo " processed.pdb"
echo " topol.top"
echo " newbox.pdb"
echo " solv.pdb"
echo " ions.tpr"
echo " solv_ions.gro"
echo ""

