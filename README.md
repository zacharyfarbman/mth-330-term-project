# MTH 330 Term Project

**Balancing Market Impact and Price Risk: Choosing a Trade Execution Horizon**
Zachary Farbman and Leineel Kristian Siquioco

## Where to find things

| Folder | Contents |
|---|---|
| `report/` | **Final report.** `MTH330_Term_Project_Report.pdf`, its Typst source `report.typ`, and `report-figures.py`, which draws the three figures (`fig-*.svg`) |
| `notebook/` | **Final notebook.** `MTH330_Term_Project_Trade_Execution_Horizon.ipynb`, with all code, plots and reflections |
| `checkpoints/checkpoint-1/` | Checkpoint 1, one version each: `checkpoint-1-farbman` (Typst source and PDF) and `checkpoint-1-siquioco.pdf` |
| `checkpoints/checkpoint-2/` | Checkpoint 2 (response to feedback): Typst source, PDF, analysis script and figure |
| `rough-work/` | Drafts and notes: Leineel's first report draft (`report-draft-siquioco.docx`) and project outline notes |
| `course-materials/` | The course's project outline and rubric |

## Rebuilding

Run these from the repository root:

```sh
python3 report/report-figures.py                     # redraw the report figures
typst compile report/report.typ report/MTH330_Term_Project_Report.pdf
python3 checkpoints/checkpoint-2/checkpoint-2-analysis.py
jupyter nbconvert --to notebook --execute --inplace notebook/MTH330_Term_Project_Trade_Execution_Horizon.ipynb
```

The notebook needs NumPy, SymPy and Matplotlib; SciPy is used for extra checks if it is installed.
