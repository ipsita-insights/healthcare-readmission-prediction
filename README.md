# Healthcare Data Analytics: Predicting 30-Day Hospital Readmission for Diabetes Patients

## Project Overview

This project focuses on analysing hospital encounter data and developing a machine learning model to estimate the probability of 30-day hospital readmission among patients with diabetes.

The project combines SQL-based data cleaning, exploratory data analysis, Power BI visualisation, machine learning, model interpretation, and Streamlit deployment into an end-to-end healthcare analytics solution.

The objective is to identify patient encounter patterns associated with readmission and demonstrate how healthcare data analytics can support retrospective risk assessment.

## Project Objectives

- Analyse hospital encounter data to understand readmission patterns.
- Perform data cleaning and feature engineering using SQL.
- Explore patient demographics, clinical measurements, medication patterns, and hospital utilisation.
- Develop an interactive Power BI dashboard.
- Build and evaluate machine learning classification models.
- Interpret model predictions and investigate feature importance.
- Deploy the final trained model through an interactive Streamlit application.

## Dataset Description

**Dataset:** Diabetes 130-US Hospitals Dataset (1999–2008)

**Source:** UCI Machine Learning Repository

Dataset characteristics:

| Attribute | Details |
|---|---:|
| Original hospital encounters | 101,766 |
| Original dataset columns | 50 |
| Unique patients | 71,518 |
| Readmission target | 30-day readmission |
| Positive class | Readmitted within 30 days |
| Negative class | Not readmitted within 30 days |

The dataset contains patient demographics, admission information, diagnoses, laboratory procedures, medications, and hospital utilisation details.

## Technology Stack

| Area | Technologies |
|---|---|
| Data Cleaning | SQL Server |
| Data Analysis | Python, Pandas, NumPy |
| Data Visualisation | Power BI, Matplotlib |
| Machine Learning | Scikit-learn |
| Model Interpretation | Feature Importance, Permutation Importance |
| Deployment | Streamlit |
| Development Environment | VS Code, Jupyter Notebook |
| Version Control | Git, GitHub |

## Project Workflow

### 1. Data Understanding and Initial Audit

- Examined the original dataset structure.
- Analysed records, columns, unique patients, and duplicate encounters.
- Investigated missing values and target distribution.
- Defined the binary 30-day readmission target.

### 2. SQL Data Cleaning and Feature Engineering

Performed data quality checks and feature engineering using SQL Server.

Created engineered features including:

- Age Group
- Total Diabetes Medications
- Medication Burden
- Length of Stay Category
- Inpatient Visit Category
- Emergency Visit Category
- Outpatient Visit Category
- Diagnosis Count Category
- Lab Procedure Category
- Medication Count Category
- Previous Visit Utilisation
- Admission Type Category
- Discharge Disposition Category
- Admission Source Category
- HbA1c Measurement Status
- Glucose Measurement Status

The resulting analytical dataset was used for subsequent analysis and modelling.

### 3. Exploratory Data Analysis and Preprocessing

- Examined demographic and clinical distributions.
- Analysed hospital utilisation and readmission patterns.
- Investigated missing and categorical values.
- Prepared numerical and categorical preprocessing pipelines.
- Used patient-level splitting to prevent the same patient from appearing in both training and testing datasets.

### 4. Power BI Dashboard

Developed a four-page interactive Power BI dashboard:

1. Cover Page
2. Executive Overview
3. Clinical Insights
4. Hospital Utilisation & Readmission Analysis

Key performance indicators included:

- Total Encounters
- Unique Patients
- 30-Day Readmissions
- 30-Day Readmission Rate
- Average Length of Stay
- Average Medications

### 5. Predictive Modelling

Developed and evaluated classification models for predicting 30-day hospital readmission.

The final modelling dataset excluded encounters with expired discharge dispositions and removed a redundant previous-visit feature.

**Final modelling dataset:**

| Attribute | Details |
|---|---:|
| Encounters | 100,114 |
| Unique patients | 70,439 |
| Predictor features | 53 |
| Target variable | Readmission_30_Days |

A patient-level train-test split was used.

**Final model:** Random Forest Classifier

Hyperparameter tuning and decision-threshold evaluation were performed before final testing.

### 6. Model Evaluation and Explainability

The final Random Forest model was evaluated on the held-out test dataset.

**Final test results:**

| Evaluation Metric | Result |
|---|---:|
| Accuracy | 57.83% |
| Precision | 16.90% |
| Recall | 68.24% |
| F1-Score | 27.09% |
| ROC-AUC | 0.6676 |
| Average Precision | 0.2187 |
| Decision Threshold | 0.45 |

The selected decision threshold of 0.45 reflects a recall-oriented classification approach.

Model interpretation included:

- Random Forest feature importance.
- Permutation feature importance.
- Feature mapping and aggregation.
- Structural leakage checks.
- Review of feature availability and limitations.

**Important finding:** Previous inpatient visits (`number_inpatient`) was among the most influential predictors.

### 7. Streamlit Deployment

Developed an interactive Streamlit application using the final trained Random Forest model.

The application allows users to enter encounter-level information, including:

- Patient demographics
- Admission details
- Hospital utilisation
- Clinical measurements
- Medical specialty
- Diabetes medication information
- Diagnosis categories

The application automatically generates engineered features and validates the model input structure before generating a prediction.

**Application outputs:**

- Estimated readmission probability
- Selected decision threshold
- Threshold-based predicted class
- Risk interpretation

## Running the Application Locally

### Prerequisites

- Python 3.11
- pip
- VS Code (recommended)

### 1. Clone the Repository

```bash
git clone https://github.com/ipsita-insights/healthcare-readmission-prediction.git
```

### 2. Navigate to the Project Folder

```bash
cd Healthcare_Readmission_Deployment
```

### 3. Create a Virtual Environment

```bash
python -m venv venv
```

### 4. Activate the Environment

Windows:

```bash
venv\Scripts\activate
```

### 5. Install Dependencies

```bash
pip install -r requirements.txt
```

### 6. Run the Streamlit Application

```bash
streamlit run app1.py
```

The application will open in your browser.

## Project Structure

```text
Healthcare_Readmission_Deployment/
│
├── deployment_artifacts/
│   ├── final_readmission_model.joblib
│   └── model_metadata.json
│
├── app1.py
├── inspect_categories.py
├── requirements.txt
├── README.md
└── .gitignore
```

## Important Limitations

- This is a retrospective academic machine learning project.
- The model has not undergone prospective or clinical validation.
- The dataset represents hospital encounters from 1999–2008.
- The model uses discharge disposition as an input feature. Therefore, this is an encounter-level/post-discharge prediction setup rather than an admission-time prediction system.
- The selected threshold prioritises recall but also produces false-positive predictions.
- Model performance should not be interpreted as evidence of clinical effectiveness.
- The application is not intended for diagnosis, treatment decisions, or direct patient-care use.

## Future Improvements

- External validation using more recent hospital datasets.
- Evaluation across different hospitals and patient populations.
- Improved handling of class imbalance and false-positive predictions.
- Additional model calibration and explainability.
- Integration of more clinically relevant features.
- Further deployment and monitoring improvements.

## Disclaimer

This project is developed strictly for academic, educational, and portfolio demonstration purposes.

The model is not clinically validated and must not be used for real-world medical decisions.

## Author

**Ipsita Rani**

Integrated B.Tech–M.Tech Biotechnology Graduate

**Areas of Interest:** Healthcare Analytics | Data Analytics | Machine Learning | SQL | Python | Power BI | SAS | EXCEL