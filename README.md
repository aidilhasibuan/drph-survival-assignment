# AI-Assisted Survival Analysis of Hospital Readmission

**[Open the rendered report on Posit Connect Cloud](https://01a2780e-7efc-3c1a-1744-b4f488518edf.share.connect.posit.cloud/)**

DrPH group continuous assessment. The scenario and all observations are synthetic.

## Group members

| Name | Matric number |
|---|---|
| Dr. Aidil Hasibuan bin Abd Rahman | 24203204 |
| Dr. Amalina binti Anuar | 24203205 |
| Dr. Yazreen Najihah binti Mohd Nor | 24203206 |
| Dr. Madiihah binti Mohamad Nasriff | 24203199 |

## Data and reproduction

`data/synthetic.csv` is a fictitious cohort of 650 adults following discharge after a heart failure admission. It is generated using a fixed seed and contains time to first readmission or censoring, event status, programme enrolment, age and prior admission. See [the data dictionary](data/dictionary.md). There is no underlying real dataset.

Install R and Quarto. In R, run `install.packages(c("survival", "knitr", "rmarkdown"))`. From the project root, run:

```sh
Rscript R/simulate.R
Rscript R/verify.R
quarto render report.qmd
```

The supplied CSV can also be used directly. Open `report.html` for the rendered report, including Appendix A (AI workflow) and Appendix B (verification and self-assessment). The prompt record is in [appendices/ai-prompts.md](appendices/ai-prompts.md). R code is in [R/](R/).
