# Healthcare Data Analytics | Predicting 30-Day Hospital Readmission for Diabetes Patients

An end-to-end healthcare analytics and machine learning project combining SQL, Python, Power BI and Streamlit to analyse hospital readmission patterns and estimate the probability of 30-day readmission among patients with diabetes.

---

## Project Overview

This project focuses on analysing historical hospital encounter data and developing a machine learning classification model to estimate the likelihood of 30-day hospital readmission among patients with diabetes.

The project demonstrates an end-to-end healthcare analytics workflow, covering data understanding, SQL-based data cleaning, feature engineering, exploratory data analysis, interactive Power BI reporting, predictive modelling, model interpretation and Streamlit deployment.

The primary objective is to identify patient encounter characteristics and hospital utilisation patterns associated with readmission and demonstrate how healthcare analytics and machine learning can support retrospective risk assessment.

**Note:** This is an encounter-level prediction project using historical hospital records. The model is designed as an academic and portfolio prototype, not a clinically validated decision-support system.

---

## Project Objectives

- Analyse hospital encounter data to understand 30-day readmission patterns.
- Perform data quality assessment, cleaning and feature engineering using SQL Server.
- Explore patient demographics, clinical measurements, medication patterns and hospital utilisation.
- Develop an interactive four-page Power BI dashboard.
- Build and evaluate machine learning classification models.
- Interpret model predictions using feature importance and permutation importance.
- Investigate potential data leakage and feature availability.
- Deploy the final trained model through an interactive Streamlit application.

---

## Dataset Description

**Dataset:** Diabetes 130-US Hospitals Dataset (1999–2008)

**Source:** UCI Machine Learning Repository

The dataset contains historical hospital encounters from 130 US hospitals between 1999 and 2008.

### Dataset Profile

| Attribute | Details |
|---|---:|
| Original hospital encounters | 101,766 |
| Original dataset columns | 50 |
| Working dataset columns (after target creation) | 51 |
| Unique patients | 71,518 |
| Duplicate full records | 0 |
| Duplicate encounter identifiers | 0 |
| Target variable | 30-day readmission |

### Target Definition

The original `readmitted` variable was transformed into a binary classification target named `Readmission_30_Days`.

| Original Value | Binary Target | Interpretation |
|---|---:|---|
| `<30` | 1 | Readmitted within 30 days |
| `>30` | 0 | Readmitted after 30 days |
| `NO` | 0 | No recorded readmission |

### Target Distribution

| Class | Encounters | Percentage |
|---|---:|---:|
| 30-day readmission (1) | 11,357 | 11.16% |
| No 30-day readmission (0) | 90,409 | 88.84% |
| **Total** | **101,766** | **100%** |

The dataset is encounter-based, meaning an individual patient may contribute multiple hospital encounters. Patient-level grouping was therefore considered during model development to prevent patient overlap between training and testing datasets.

---

## Technology Stack

| Category | Technologies |
|---|---|
| Database Management | Microsoft SQL Server |
| Data Cleaning | SQL |
| Data Analysis | Python, Pandas, NumPy |
| Data Visualisation | Power BI, Matplotlib |
| Machine Learning | Scikit-learn |
| Model Interpretation | Random Forest Feature Importance, Permutation Importance |
| Deployment | Streamlit |
| Development Environment | VS Code, Jupyter Notebook |
| Version Control | Git, GitHub |

---

## Project Workflow

### Phase 1: Data Understanding and Initial Audit

The initial phase focused on understanding the dataset structure, identifying data quality issues and defining the prediction target.

Key activities:

- Examined dataset dimensions and column information.
- Identified unique patients and encounter identifiers.
- Checked duplicate records and duplicate encounter IDs.
- Investigated missing values and question-mark placeholders.
- Analysed the distribution of the original readmission variable.
- Created the binary 30-day readmission target.

**Key findings:**

- 101,766 hospital encounters.
- 71,518 unique patients.
- No duplicate full records.
- 11.16% of encounters resulted in recorded readmission within 30 days.

### Phase 2: SQL Data Cleaning and Feature Engineering

Microsoft SQL Server was used to perform data validation, standardisation, data cleaning and feature engineering.

Key activities:

- Standardised missing-value representations.
- Replaced question-mark placeholders with `Unknown` in selected categorical fields.
- Standardised laboratory measurement values.
- Created the binary readmission target.
- Developed additional analytical categories.
- Validated the cleaned dataset and engineered columns.

**Engineered Features:**

| Feature | Description |
|---|---|
| Age_Group | Patient age categories |
| Readmission_30_Days | Binary readmission target |
| Total_Diabetes_Medications | Count of diabetes medications |
| Medication_Burden | Diabetes medication burden categories |
| Length_of_Stay_Category | Hospital stay duration categories |
| Inpatient_Visit_Category | Previous inpatient visit categories |
| Emergency_Visit_Category | Previous emergency visit categories |
| Outpatient_Visit_Category | Previous outpatient visit categories |
| Diagnosis_Count_Category | Diagnosis count categories |
| Lab_Procedure_Category | Laboratory procedure categories |
| Medication_Count_Category | Medication count categories |
| Total_Previous_Visits | Sum of previous inpatient, outpatient and emergency visits |
| Previous_Visit_Utilization | Previous hospital utilisation categories |
| Admission_Type_Category | Admission type classifications |
| Discharge_Disposition_Category | Discharge destination classifications |
| Admission_Source_Category | Admission source classifications |
| HbA1c_Measurement_Status | HbA1c measurement status |
| Glucose_Measurement_Status | Glucose measurement status |

**SQL Validation Results:**

| Validation | Result |
|---|---:|
| Cleaned dataset records | 101,766 |
| Cleaned dataset columns | 68 |
| Unique encounter IDs | 101,766 |
| Duplicate encounter IDs | 0 |
| Engineered columns | 18 |
| Nulls in engineered columns | 0 |
| Null target values | 0 |

The cleaned SQL table was named `dbo.diabetic_data_cleaned_v2`.

### Phase 3: Exploratory Data Analysis and Preprocessing

Python was used to explore the cleaned dataset and prepare the features for supervised machine learning.

Key activities:

- Analysed patient demographics and clinical characteristics.
- Explored medication and hospital utilisation patterns.
- Examined laboratory measurement status.
- Investigated categorical and numerical feature distributions.
- Constructed numerical and categorical preprocessing pipelines.
- Applied missing-value imputation and feature scaling.
- Performed categorical encoding.
- Evaluated class imbalance.
- Implemented patient-level train-test splitting.

**Patient-Level Data Split:**

The final modelling cohort contained 100,114 encounters after excluding 1,652 encounters with expired discharge dispositions.

| Partition | Encounters | Unique Patients |
|---|---:|---:|
| Training | 80,039 | 56,351 |
| Testing | 20,075 | 14,088 |
| **Total** | **100,114** | **70,439** |

A patient-level split was implemented to ensure that the same patient's encounters did not appear in both training and testing datasets.

The preprocessing pipeline was fitted on training data and subsequently applied to the held-out data to avoid information leakage during preprocessing.

### Phase 4: Power BI Dashboard

Developed a four-page interactive Power BI dashboard to present descriptive insights into demographic, clinical and hospital utilisation patterns associated with 30-day readmission.

**Dashboard Pages:**

1. Cover Page
2. Executive Overview
3. Clinical Insights
4. Hospital Utilization & Readmission Analysis

**Key Performance Indicators:**

- Total Encounters
- Unique Patients
- 30-Day Readmissions
- 30-Day Readmission Rate
- Average Length of Stay
- Average Medications

## Power BI Dashboard Preview

The interactive Power BI dashboard provides descriptive insights into hospital readmission patterns across demographic, clinical and hospital utilisation dimensions.

### 1. Cover Page

![Dashboard Cover Page](./01_cover_page.png)

### 2. Executive Overview

Provides an overview of hospital encounters, patient demographics, readmission distribution and age-group patterns.

![Executive Overview](./02_executive_overview.png)

### 3. Clinical Insights

Explores primary and secondary diagnosis categories, HbA1c and glucose measurement status, insulin usage, medication count and laboratory procedures.

![Clinical Insights](./03_clinical_insights.png)

### 4. Hospital Utilization & Readmission Analysis

Examines admission types, admission sources, discharge dispositions, hospital stay duration and previous inpatient, outpatient and emergency visits.

![Hospital Utilization](./04_hospital_utilization.png)

The dashboard provides descriptive insights into historical encounter patterns. These associations should not be interpreted as evidence of causation.

### Phase 5: Predictive Modelling

Developed and evaluated supervised machine learning classification models to estimate the likelihood of 30-day hospital readmission.

**Final Modelling Cohort:**

| Attribute | Details |
|---|---:|
| Original encounters | 101,766 |
| Expired discharge encounters excluded | 1,652 |
| Final modelling encounters | 100,114 |
| Unique patients | 70,439 |
| Numerical predictors | 9 |
| General categorical predictors | 43 |
| Special categorical predictor | Medical specialty |
| Total predictors | 53 |
| Target variable | Readmission_30_Days |

`Total_Previous_Visits` was excluded from the final predictor set because it is a deterministic sum of the three individual previous-visit variables.

**Final Selected Model:** Random Forest Classifier

Hyperparameter tuning and decision-threshold evaluation were performed before the final model evaluation.

**Selected Hyperparameters:**

| Hyperparameter | Value |
|---|---|
| n_estimators | 200 |
| max_depth | 15 |
| min_samples_split | 20 |
| min_samples_leaf | 10 |
| max_features | sqrt |
| class_weight | balanced |
| random_state | 42 |

The final decision threshold was set to 0.45 using validation data as a recall-oriented compromise.

### Phase 6: Model Evaluation and Explainability

The final Random Forest model was evaluated using the independent held-out test dataset.

**Final Test Performance:**

| Evaluation Metric | Result |
|---|---:|
| Accuracy | 57.83% |
| Precision | 16.90% |
| Recall | 68.24% |
| F1-Score | 27.09% |
| ROC-AUC | 0.6676 |
| Average Precision | 0.2187 |
| Decision Threshold | 0.45 |

**Confusion Matrix:**

| | Predicted 0 | Predicted 1 |
|---|---:|---:|
| Actual 0 | 10,036 (TN) | 7,734 (FP) |
| Actual 1 | 732 (FN) | 1,573 (TP) |

The model identified 1,573 out of 2,305 actual positive encounters, while generating 7,734 false-positive predictions.

The selected threshold prioritises recall but also results in a substantial false-positive burden.

**Model Interpretation Techniques:**

- Mean Decrease in Impurity (MDI) feature importance.
- Permutation feature importance.
- Aggregation of transformed feature importance to original input features.
- Structural leakage checks.
- Predictor and feature availability assessment.

**Key Finding:**

`number_inpatient`, representing previous inpatient utilisation, was the leading feature under both feature importance methods.

Discharge disposition also ranked highly, although its categorical representation and coded identifier contain overlapping information.

These importance scores represent model-specific associations and should not be interpreted as causal relationships.

### Phase 7: Streamlit Deployment

Developed an interactive Streamlit application using the final trained Random Forest pipeline.

The application accepts encounter-level inputs and prepares the required model features before generating a prediction.

**Application Input Categories:**

- Patient demographics
- Admission details
- Hospital utilisation
- Clinical measurements
- Medical specialty
- Diabetes medication information
- Diagnosis categories

**Application Functionality:**

- Loads the trained preprocessing and classification pipeline.
- Automatically generates required engineered features.
- Constructs the input DataFrame using the expected feature order.
- Validates the 53-feature model input schema.
- Estimates the probability of 30-day readmission.
- Applies the selected decision threshold of 0.45.
- Displays the threshold-based predicted classification.

**Prediction Timing:**

The model includes `discharge_disposition_id` as a predictor. Therefore, the application represents an encounter-level, at-discharge prediction prototype rather than an admission-time prediction system.

The application was implemented and tested locally using Streamlit.

---

## Running the Application Locally

### Prerequisites

- Python 3.11
- pip
- Git
- VS Code (recommended)

### 1. Clone the Repository

```bash
git clone https://github.com/ipsita-insights/healthcare-readmission-prediction.git
```

### 2. Navigate to the Repository

```bash
cd healthcare-readmission-prediction
```

### 3. Create a Virtual Environment

```bash
python -m venv venv
```

### 4. Activate the Environment

**Windows:**

```bash
venv\Scripts\activate
```

### 5. Install Dependencies

```bash
pip install -r requirements.txt
```

### 6. Run the Streamlit Application

```bash
streamlit run deployment/app.py
```

The application will open in your default web browser.

**Note:** Ensure that the trained model and metadata files are available in the `deployment_artifacts/` directory and that the application uses the correct relative paths.

---

## Repository Structure

```text
healthcare-30-day-readmission/
│
├── README.md
├── .gitignore
├── requirements.txt
│
├── data/
│   ├── raw/
│   │   └── diabetic_data.csv
│   │
│   └── data_dictionary/
│       └── healthcare_readmission_data_dictionary.xlsx
│
├── sql/
│   └── 01_data_cleaning_and_feature_engineering.sql
│
├── notebooks/
│   ├── 01_data_understanding_and_eda.ipynb
│   └── 02_predictive_modelling_and_evaluation.ipynb
│
├── powerbi/
│   ├── healthcare_readmission_dashboard.pbix
│   │
│   └── dashboard_screenshots/
│       ├── 01_cover_page.png
│       ├── 02_executive_overview.png
│       ├── 03_clinical_insights.png
│       └── 04_hospital_utilization.png
│
├── documentation/
│   └── healthcare_project_documentation.pdf
│
├── deployment/
│   ├── app.py
│   └── inspect_categories.py
│
└── deployment_artifacts/
    ├── final_readmission_model.joblib
    └── model_metadata.json
```

---

## Key Findings and Business Recommendations

The analysis identified several patterns that may be useful for further operational investigation.

- Previous inpatient utilisation was strongly associated with readmission in the historical dataset.
- Encounters involving four or more previous inpatient visits showed an observed readmission rate of approximately 30.7%.
- Discharge disposition demonstrated an association with readmission patterns.
- Differences were observed across medication counts, insulin usage and laboratory measurement categories.
- Admission source groups showed variation in observed readmission rates.

**Potential Operational Recommendations:**

1. Investigate previous inpatient utilisation as a potential indicator for enhanced post-discharge review.
2. Examine discharge planning and post-discharge support patterns across different discharge destinations.
3. Explore medication and laboratory monitoring patterns through further clinical and operational analysis.
4. Evaluate the model's false-positive burden before considering any potential operational application.
5. Prioritise external and temporal validation using more recent hospital datasets.

These findings are descriptive and exploratory. They do not establish causation or demonstrate clinical effectiveness.

---

## Limitations

- The dataset contains historical hospital encounters from 1999–2008.
- The dataset represents 130 US hospitals and may not reflect current healthcare practices or other populations.
- The model has not undergone external hospital validation.
- No prospective clinical validation has been performed.
- The precision of 16.90% indicates a substantial false-positive burden.
- Rare discharge categories may affect model stability.
- The model uses discharge disposition as an input, making it an at-discharge rather than an admission-time prediction prototype.
- A complete timestamp-level audit of all predictor availability has not been performed.
- Subgroup fairness, calibration, decision-curve analysis and prospective workflow evaluation remain areas for future work.

---

## Future Improvements

- External validation using newer and geographically diverse hospital datasets.
- Temporal validation using more recent patient encounter records.
- Improved handling of class imbalance and false-positive predictions.
- Further model calibration and decision-threshold optimisation.
- Additional explainability using appropriate model interpretation techniques.
- Subgroup performance and fairness evaluation.
- Further assessment of feature availability at the intended prediction point.
- Streamlit application improvements and deployment monitoring.

---

## Disclaimer

This project is developed strictly for academic, educational and portfolio demonstration purposes.

The dataset and model are historical and have not undergone prospective or clinical validation.

The application must not be used for diagnosis, treatment, triage, discharge decisions or any other real-world clinical decision-making.

Any future clinical application would require appropriate clinical governance, privacy and security controls, external validation, prospective evaluation and relevant regulatory review.

---

## Author

**Ipsita Rani**

Integrated B.Tech–M.Tech Biotechnology Graduate

**Technical Skills:** SQL | Python | Power BI | Excel | SAS | Machine Learning | Healthcare Analytics

**Areas of Interest:** Healthcare Data Analytics | Data Analytics | Machine Learning | Business Intelligence
---

*Developed as an end-to-end healthcare analytics and machine learning portfolio project.*
