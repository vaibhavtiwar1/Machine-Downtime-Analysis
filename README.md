# Machine Downtime Analysis: From Sensor Data to a ₹-Costed Failure Alert

Unplanned stops on a CNC shop floor cost money in lost output and emergency repairs. This project uses sensor readings from three Makino machines to answer one business question:

> **When should maintenance step in, and what is that worth?**

## Key Result

A simple **two-sensor rule** catches **93% of failures** and, at an assumed 5% real failure rate, saves about **₹157 lakh per 1,000 readings**. That is roughly **82% of the value** of the best machine learning model, with no software needed on the shop floor.

**Rule B (recommended for rollout):** raise an alert when
- hydraulic pressure is **at or below 100 bar** and torque is **at or below 31.6 Nm**, or
- torque is **at or below 18 Nm** at any pressure.

![Net saving by alert option](reports/figures/net_saving_comparison.png)

| Option | Failures caught | False alarm rate | Net saving per 1,000 readings |
|---|---|---|---|
| Gradient Boosting model | 100% | 1.4% | ₹190.6 lakh |
| **Rule B: hydraulic pressure + torque** | **93%** | **16.0%** | **₹156.8 lakh** |
| Logistic Regression | 91% | 13.6% | ₹155.0 lakh |
| Rule A: hydraulic pressure < 90 bar | 63% | 19.0% | ₹94.9 lakh |
| Inspect after every reading | 100% | 100% | ₹50.0 lakh |

*Evaluated on the most recent 25% of readings (time-based split). Costs are illustrative: ₹4,00,000 per unplanned stop and ₹15,000 per inspection.*

## Recommendation

1. **Roll out Rule B now.** Operators can read it straight off two gauges.
2. **Pilot the gradient boosting model alongside it** on live data. Its near-perfect score here (test AUC 1.0) suggests the dataset is synthetic, so it must prove itself on real readings first.
3. **Do not inspect after every reading.** Below a 5% failure rate it loses money.

## What the Data Shows

- **The machines do not differ.** Failure rates are 49% to 52% on all three (chi-square p = 0.48). Risk follows operating conditions, not machine ID.
- **Hydraulic pressure is the clearest single signal.** Below 80 bar, about 9 in 10 readings are failures; between 100 and 120 bar almost none are.
- **Torque explains what pressure misses.** Over half of the failures above 100 bar come with very low torque (18 Nm or less), which is why a pressure-only rule misses a third of failures.

<p float="left">
<img src="reports/figures/failure_rate_by_hp_band.png" width="48%"/>
<img src="reports/figures/failure_rate_by_machine.png" width="48%"/>
</p>

## Approach

1. **Data checks** (`sql/data_quality_checks.sql`, notebook 01): no duplicates, 143 missing cells (under 0.5%), `Assembly_Line_No` dropped as it duplicates `Machine_ID`. Outliers are flagged but kept, because extreme readings can be the failure signal.
2. **Focused EDA** (notebook 01): failure rate by machine, by sensor band and over time.
3. **Alert options** (notebook 02): two readable rules, logistic regression and gradient boosting, trained on older readings and tested on newer ones. Missing values are filled inside the model pipeline to avoid leakage.
4. **Business case** (notebook 02): each option is scored in ₹, with the alert threshold chosen to maximise net saving, plus a sensitivity check across real failure rates from 1% to 20%.

## Limitations

- The dataset is balanced to about 50% failures, far above a real plant. Results are re-scaled to an assumed 5% failure rate.
- Each row is a snapshot taken *in* the failure state. This supports an alert for a machine that is failing now, not a forecast days ahead. Predicting failures in advance would need continuous time-stamped sensor logs, downtime durations and maintenance records.
- Costs are illustrative. Change `COST_PER_STOP` and `COST_PER_INSPECTION` in notebook 02 to plant figures and re-run.

## Repository Structure

```
├── data/
│   ├── machine_downtime.csv            # raw data (2,500 readings, 16 columns)
│   └── machine_downtime_clean.csv      # output of notebook 01
├── notebooks/
│   ├── 01_Data_Cleaning_and_EDA.ipynb
│   └── 02_Downtime_Alert_Model.ipynb
├── sql/
│   └── data_quality_checks.sql
├── reports/
│   └── figures/                        # charts used in this README and the deck
├── Final Presentation.pptx             # updated deck
├── archive/                            # original internship files
└── requirements.txt
```

## How to Run

```bash
git clone https://github.com/vaibhavtiwar1/Machine-Downtime-Analysis.git
cd Machine-Downtime-Analysis
pip install -r requirements.txt
cd notebooks
jupyter notebook   # run 01 first, then 02
```

## Credits

The original analysis was carried out during an internship at Innodatatics, sponsored by Sharat Manikonda and Bharani Kr. Depuru, with Mihir Jain (Data Scientist) and Vaibhav Tiwari (Data Analyst). The original files are kept in `archive/`.

**Extended by Vaibhav Tiwari:** fixed the cleaning pipeline, added the time-based model comparison, the ₹ business case and the recommendation.
