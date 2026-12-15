# Data dictionary

Each row represents one simulated adult discharged after an admission for heart failure.

| CSV variable | Type | Meaning and coding |
|---|---|---|
| months | Numeric | Time since index discharge, in months, to first all-cause readmission or right censoring. Greater than 0 and at most 24. |
| event | Integer | 1 = first all-cause readmission observed. 0 = follow-up ended before an observed readmission, either through simulated loss to follow-up or at 24 months. |
| programme | Integer | 0 = usual follow-up (reference). 1 = enrolled in a structured follow-up programme at discharge. |
| age | Integer | Age at discharge in years, 30–85. Analysed after subtracting 58 and dividing by 10. |
| previous | Integer | 0 = no hospital admission in the 12 months before the index admission (reference). 1 = at least one. |

R derives the categorical display variable `group` from `programme` and the centred age variable `age10` from `age`. No identifier is collected. Death is outside the simulation.
