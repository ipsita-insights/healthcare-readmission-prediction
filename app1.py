# ============================================================
# PHASE 7 – STREAMLIT DEPLOYMENT
# Healthcare Readmission Prediction
# ============================================================

import os
import joblib
import pandas as pd
import streamlit as st


# ============================================================
# PAGE CONFIGURATION
# ============================================================

st.set_page_config(
    page_title="Healthcare Readmission Prediction",
    page_icon="🏥",
    layout="wide"
)


# ============================================================
# CUSTOM APPLICATION STYLING
# ============================================================

st.markdown(
    """
    <style>
        .block-container {
            padding-top: 2rem;
            padding-bottom: 3rem;
            max-width: 1250px;
        }

        .main-title {
            font-size: 34px;
            font-weight: 700;
            color: #17365D;
            margin-bottom: 5px;
        }

        .sub-title {
            font-size: 17px;
            color: #64748B;
            margin-bottom: 22px;
        }

        div[data-testid="stMetric"] {
            background-color: #F5F8FC;
            padding: 18px;
            border-radius: 12px;
            border: 1px solid #E2E8F0;
        }

        div.stButton > button {
            border-radius: 8px;
            font-weight: 600;
            min-height: 44px;
        }

        div[data-testid="stProgressBar"] > div > div > div {
            border-radius: 10px;
        }
    </style>
    """,
    unsafe_allow_html=True
)


# ============================================================
# MODEL LOADING
# ============================================================

MODEL_PATH = os.path.join(
    "deployment_artifacts",
    "final_readmission_model.joblib"
)


@st.cache_resource
def load_model():
    """Load the trained model bundle once and cache it."""
    if not os.path.exists(MODEL_PATH):
        raise FileNotFoundError(
            f"Model file not found: {MODEL_PATH}. "
            "Check that deployment_artifacts contains the model file."
        )
    return joblib.load(MODEL_PATH)


try:
    model_bundle = load_model()
    model = model_bundle["model"]
    threshold = float(model_bundle["threshold"])
    feature_columns = list(model_bundle["feature_columns"])

except Exception as exc:
    st.error(f"Unable to load the trained model: {exc}")
    st.stop()


# ============================================================
# CONSTANTS AND HELPER FUNCTIONS
# ============================================================

MEDICATION_COLUMNS = [
    "metformin",
    "repaglinide",
    "nateglinide",
    "chlorpropamide",
    "glimepiride",
    "acetohexamide",
    "glipizide",
    "glyburide",
    "tolbutamide",
    "pioglitazone",
    "rosiglitazone",
    "acarbose",
    "miglitol",
    "troglitazone",
    "tolazamide",
    "insulin",
    "glyburide_metformin",
    "glipizide_metformin",
    "glimepiride_pioglitazone",
    "metformin_rosiglitazone",
    "metformin_pioglitazone"
]

MEDICATION_COUNT_COLUMNS = MEDICATION_COLUMNS + ["examide", "citoglipton"]
MEDICATION_OPTIONS = ["No", "Steady", "Up", "Down"]

DIAGNOSIS_CATEGORIES = [
    "Blood Diseases",
    "Circulatory System Diseases",
    "Congenital Conditions",
    "Digestive System Diseases",
    "Endocrine and Metabolic Diseases",
    "External Causes",
    "Genitourinary System Diseases",
    "Infectious Diseases",
    "Injury and Poisoning",
    "Mental Disorders",
    "Musculoskeletal Diseases",
    "Neoplasms",
    "Nervous System Diseases",
    "Pregnancy-related Conditions",
    "Respiratory System Diseases",
    "Skin Diseases",
    "Supplementary Classification",
    "Symptoms and Ill-defined Conditions",
    "Unknown"
]


def calculate_total_diabetes_medications(patient_data):
    """Count medication fields with a status of Steady, Up, or Down.

    examide and citoglipton are constant 'No' in the source dataset,
    so they are included in the count logic as zero-contribution fields.
    """
    return sum(
        1
        for medication in MEDICATION_COUNT_COLUMNS
        if patient_data.get(medication, "No") in ["Steady", "Up", "Down"]
    )


def engineer_features(
    age,
    num_lab_procedures,
    admission_type_id,
    discharge_disposition_id,
    admission_source_id,
    A1Cresult,
    max_glu_serum,
    medication_data
):
    """Create the eight engineered features expected by the model."""

    # Age group
    if age in ["[0-10)", "[10-20)", "[20-30)"]:
        age_group = "Below 30"
    elif age in ["[30-40)", "[40-50)"]:
        age_group = "30-50"
    elif age in ["[50-60)", "[60-70)"]:
        age_group = "50-70"
    else:
        age_group = "70+"

    # Total active diabetes medications
    total_diabetes_medications = calculate_total_diabetes_medications(
        medication_data
    )

    # Lab procedure category
    if 1 <= num_lab_procedures <= 30:
        lab_procedure_category = "Low Lab Utilization"
    elif 31 <= num_lab_procedures <= 60:
        lab_procedure_category = "Moderate Lab Utilization"
    elif 61 <= num_lab_procedures <= 90:
        lab_procedure_category = "High Lab Utilization"
    elif num_lab_procedures > 90:
        lab_procedure_category = "Very High Lab Utilization"
    else:
        lab_procedure_category = "Unknown"

    # Admission type category
    admission_type_mapping = {
        1: "Emergency",
        2: "Urgent",
        3: "Elective",
        4: "Newborn",
        5: "Not Available",
        6: "Null Admission Type",
        7: "Trauma Center",
        8: "Not Mapped"
    }
    admission_type_category = admission_type_mapping.get(
        admission_type_id, "Unknown"
    )

    # Discharge disposition category
    discharge_mapping = {
        1: "Discharged to Home",
        2: "Short-Term Hospital",
        3: "Skilled Nursing Facility",
        4: "Intermediate Care Facility",
        5: "Other Institution",
        6: "Home Health Service",
        7: "Left Against Medical Advice",
        8: "Home IV Provider",
        9: "Admitted to Same Hospital",
        10: "Neonatal Discharge",
        12: "Still Patient / Outpatient Return",
        13: "Hospice",
        14: "Hospice",
        15: "Other Transfer",
        16: "Other Transfer",
        17: "Other Transfer",
        18: "Other Transfer",
        22: "Rehabilitation Facility",
        23: "Long-Term Care Hospital",
        24: "Medicaid Nursing Facility",
        25: "Not Mapped",
        27: "Federal Healthcare Facility",
        28: "Rehabilitation Facility"
    }
    discharge_disposition_category = discharge_mapping.get(
        discharge_disposition_id, "Unknown"
    )

    # Admission source category
    source_mapping = {
        1: "Physician Referral",
        2: "Clinic Referral",
        3: "HMO Referral",
        4: "Hospital Transfer",
        5: "Skilled Nursing Transfer",
        6: "Healthcare Facility Transfer",
        7: "Emergency Room",
        8: "Court / Law Enforcement",
        9: "Not Available",
        10: "Critical Access Hospital Transfer",
        11: "Birth Related",
        13: "Birth Related",
        14: "Birth Related",
        17: "Unknown / Not Mapped",
        20: "Unknown / Not Mapped",
        22: "Healthcare Facility Transfer",
        25: "Unknown / Not Mapped"
    }
    admission_source_category = source_mapping.get(
        admission_source_id, "Other"
    )

    # Measurement status
    hba1c_measurement_status = (
        "Not Measured" if A1Cresult == "Not Measured" else "Measured"
    )
    glucose_measurement_status = (
        "Not Measured" if max_glu_serum == "Not Measured" else "Measured"
    )

    return {
        "Age_Group": age_group,
        "Total_Diabetes_Medications": total_diabetes_medications,
        "Lab_Procedure_Category": lab_procedure_category,
        "Admission_Type_Category": admission_type_category,
        "Discharge_Disposition_Category": discharge_disposition_category,
        "Admission_Source_Category": admission_source_category,
        "HbA1c_Measurement_Status": hba1c_measurement_status,
        "Glucose_Measurement_Status": glucose_measurement_status
    }


# ============================================================
# SIDEBAR – MODEL AND PROJECT INFORMATION
# ============================================================

with st.sidebar:
    st.title("🏥 Healthcare Analytics")
    st.write("30-Day Readmission Prediction")
    st.divider()

    st.subheader("Model Information")
    st.write("**Algorithm:** Random Forest")
    st.write("**Model Type:** Supervised Learning")
    st.write("**Input Features:**", len(feature_columns))
    st.write("**Decision Threshold:**", f"{threshold:.0%}")

    st.divider()
    st.subheader("Project Information")
    st.write("**Dataset:** Diabetes 130-US Hospitals")
    st.write("**Source records:** 101,766")
    st.write("**Project:** Healthcare Data Analytics")

    st.divider()
    st.caption(
        "Academic machine-learning prototype. "
        "Not intended for clinical decision-making."
    )


# ============================================================
# MAIN DASHBOARD HEADER
# ============================================================

st.markdown(
    '<div class="main-title">🏥 Healthcare Readmission Prediction</div>',
    unsafe_allow_html=True
)
st.markdown(
    '<div class="sub-title">Predicting 30-Day Hospital Readmission for Diabetes Patients</div>',
    unsafe_allow_html=True
)
st.write(
    "An interactive healthcare analytics application powered by a "
    "trained Random Forest classification model."
)

metric_col1, metric_col2, metric_col3 = st.columns(3)
metric_col1.metric("Model", "Random Forest")
metric_col2.metric("Input Features", len(feature_columns))
metric_col3.metric("Decision Threshold", f"{threshold:.0%}")

st.success("Final trained model loaded successfully.")
st.info(
    "This is a retrospective academic prototype. It is not clinically "
    "validated and must not be used to make patient-care decisions."
)
st.divider()


# ============================================================
# PATIENT ENCOUNTER INPUT FORM
# ============================================================

st.header("Patient Encounter Details")
st.caption("Enter encounter information to generate a model prediction.")

# 1. Demographics
st.subheader("1. Patient Demographics")
demo_col1, demo_col2 = st.columns(2)

with demo_col1:
    race = st.selectbox(
        "Race",
        ["Caucasian", "AfricanAmerican", "Asian", "Hispanic", "Other", "Unknown"]
    )
    gender = st.selectbox(
        "Gender",
        ["Female", "Male", "Unknown/Invalid"]
    )
    age = st.selectbox(
        "Age Group",
        [
            "[0-10)", "[10-20)", "[20-30)", "[30-40)", "[40-50)",
            "[50-60)", "[60-70)", "[70-80)", "[80-90)", "[90-100)"
        ]
    )

with demo_col2:
    weight = st.selectbox(
        "Weight",
        [
            ">200", "[0-25)", "[25-50)", "[50-75)", "[75-100)",
            "[100-125)", "[125-150)", "[150-175)", "[175-200)", "Unknown"
        ]
    )
    payer_code = st.selectbox(
        "Payer Code",
        [
            "BC", "CH", "CM", "CP", "DM", "FR", "HM", "MC", "MD",
            "MP", "OG", "OT", "PO", "SI", "SP", "UN", "WC", "Unknown"
        ]
    )

st.divider()

# 2. Admission details
st.subheader("2. Admission Details")
admission_col1, admission_col2 = st.columns(2)

with admission_col1:
    admission_type_id = st.selectbox(
        "Admission Type ID", [1, 2, 3, 4, 5, 6, 7, 8]
    )
    admission_source_id = st.selectbox(
        "Admission Source ID",
        [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14, 17, 20, 22, 25]
    )

with admission_col2:
    discharge_disposition_id = st.selectbox(
        "Discharge Disposition ID",
        [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 13, 14, 15, 16, 17, 18,
         22, 23, 24, 25, 27, 28]
    )
    time_in_hospital = st.number_input(
        "Length of Hospital Stay (Days)",
        min_value=1,
        max_value=14,
        value=3,
        step=1
    )

st.caption(
    "Note: The model includes discharge disposition as an input. "
    "Therefore, this prototype reflects an encounter-level/post-discharge "
    "prediction setup, not an admission-time prediction."
)
st.divider()

# 3. Hospital utilisation
st.subheader("3. Hospital Utilisation Details")
util_col1, util_col2 = st.columns(2)

with util_col1:
    num_lab_procedures = st.number_input(
        "Number of Lab Procedures", min_value=0, value=40, step=1
    )
    num_procedures = st.number_input(
        "Number of Procedures", min_value=0, value=1, step=1
    )
    num_medications = st.number_input(
        "Number of Medications", min_value=0, value=10, step=1
    )
    number_outpatient = st.number_input(
        "Previous Outpatient Visits", min_value=0, value=0, step=1
    )

with util_col2:
    number_emergency = st.number_input(
        "Previous Emergency Visits", min_value=0, value=0, step=1
    )
    number_inpatient = st.number_input(
        "Previous Inpatient Visits", min_value=0, value=0, step=1
    )
    number_diagnoses = st.number_input(
        "Number of Diagnoses", min_value=1, max_value=16, value=5, step=1
    )

st.divider()

# 4. Clinical measurements and specialty
st.subheader("4. Clinical Measurements & Medical Specialty")
clinical_col1, clinical_col2 = st.columns(2)

with clinical_col1:
    max_glu_serum = st.selectbox(
        "Maximum Glucose Serum Result",
        ["Not Measured", "Norm", ">200", ">300"]
    )
    A1Cresult = st.selectbox(
        "HbA1c Test Result",
        ["Not Measured", "Norm", ">7", ">8"]
    )

with clinical_col2:
    medical_specialty = st.text_input(
        "Medical Specialty",
        value="Unknown",
        help="Enter a specialty from the dataset, or leave blank for Unknown."
    )
    medical_specialty = medical_specialty.strip() or "Unknown"

st.divider()

# 5. Diabetes medications
st.subheader("5. Diabetes Medication Details")
st.caption(
    "Choose the status for each medication. Select No when the medication "
    "was not prescribed."
)

medication_data = {}
med_cols = st.columns(3)
for index, medication in enumerate(MEDICATION_COLUMNS):
    with med_cols[index % 3]:
        medication_data[medication] = st.selectbox(
            medication.replace("_", " ").title(),
            MEDICATION_OPTIONS,
            index=0,
            key=f"med_{medication}"
        )

med_change_col1, med_change_col2 = st.columns(2)
with med_change_col1:
    change = st.selectbox("Medication Change", ["No", "Ch"])
with med_change_col2:
    diabetesMed = st.selectbox("Diabetes Medication Prescribed", ["No", "Yes"])

st.divider()

# 6. Diagnosis categories
st.subheader("6. Diagnosis Categories")
st.caption(
    "Select the diagnosis categories used by the trained model. "
    "These fields accept categories, not raw ICD diagnosis codes."
)

diag_col1, diag_col2, diag_col3 = st.columns(3)
with diag_col1:
    diag_1_Category = st.selectbox(
        "Primary Diagnosis Category", DIAGNOSIS_CATEGORIES, key="diag_1"
    )
with diag_col2:
    diag_2_Category = st.selectbox(
        "Secondary Diagnosis Category", DIAGNOSIS_CATEGORIES, key="diag_2"
    )
with diag_col3:
    diag_3_Category = st.selectbox(
        "Additional Diagnosis Category", DIAGNOSIS_CATEGORIES, key="diag_3"
    )


# ============================================================
# AUTOMATIC FEATURE ENGINEERING
# ============================================================

engineered_features = engineer_features(
    age=age,
    num_lab_procedures=num_lab_procedures,
    admission_type_id=admission_type_id,
    discharge_disposition_id=discharge_disposition_id,
    admission_source_id=admission_source_id,
    A1Cresult=A1Cresult,
    max_glu_serum=max_glu_serum,
    medication_data=medication_data
)

with st.expander("View Automatically Generated Features", expanded=False):
    st.json(engineered_features)


# ============================================================
# PREPARE MODEL INPUT AND VALIDATE SCHEMA
# ============================================================

patient_input = {
    "race": race,
    "gender": gender,
    "age": age,
    "weight": weight,
    "admission_type_id": admission_type_id,
    "discharge_disposition_id": discharge_disposition_id,
    "admission_source_id": admission_source_id,
    "time_in_hospital": time_in_hospital,
    "payer_code": payer_code,
    "medical_specialty": medical_specialty,
    "num_lab_procedures": num_lab_procedures,
    "num_procedures": num_procedures,
    "num_medications": num_medications,
    "number_outpatient": number_outpatient,
    "number_emergency": number_emergency,
    "number_inpatient": number_inpatient,
    "number_diagnoses": number_diagnoses,
    "max_glu_serum": max_glu_serum,
    "A1Cresult": A1Cresult,
    "change": change,
    "diabetesMed": diabetesMed,
    **engineered_features,
    "diag_1_Category": diag_1_Category,
    "diag_2_Category": diag_2_Category,
    "diag_3_Category": diag_3_Category
}

patient_input.update(medication_data)

missing_features = [col for col in feature_columns if col not in patient_input]
extra_features = [col for col in patient_input if col not in feature_columns]

if missing_features or extra_features:
    st.error("The patient input does not match the model's expected schema.")
    st.write("Missing features:", missing_features)
    st.write("Extra features:", extra_features)
    st.stop()

# Enforce the exact feature order used during model training.
input_df = pd.DataFrame([patient_input], columns=feature_columns)

schema_is_valid = (
    input_df.shape[1] == len(feature_columns)
    and input_df.columns.tolist() == feature_columns
)

with st.expander("Model Input Validation", expanded=False):
    validation_col1, validation_col2, validation_col3 = st.columns(3)
    validation_col1.metric("Expected Features", len(feature_columns))
    validation_col2.metric("Actual Features", input_df.shape[1])
    validation_col3.metric("Schema Valid", "Yes" if schema_is_valid else "No")
    st.write("Feature order correct:", schema_is_valid)
    st.write("Missing features:", missing_features)
    st.write("Extra features:", extra_features)
    st.dataframe(input_df, width="stretch")


# ============================================================
# READMISSION PREDICTION
# ============================================================

st.divider()
st.header("7. Readmission Risk Prediction")
st.write(
    "When you are ready, select the button below to calculate the model's "
    "estimated probability for this encounter."
)

if st.button("Predict 30-Day Readmission Risk", type="primary", use_container_width="stretch"):
    try:
        if not schema_is_valid:
            st.error("Model input validation failed. Please review the inputs.")
            st.stop()

        prediction_probability = float(model.predict_proba(input_df)[0][1])
        prediction = int(prediction_probability >= threshold)

        st.divider()
        st.subheader("Prediction Results")

        result_col1, result_col2 = st.columns(2)
        result_col1.metric(
            "Estimated Readmission Probability",
            f"{prediction_probability * 100:.2f}%"
        )
        result_col2.metric(
            "Decision Threshold",
            f"{threshold * 100:.0f}%"
        )

        st.write("Probability indicator")
        st.progress(min(max(prediction_probability, 0.0), 1.0))

        if prediction == 1:
            st.error(
                "Higher Predicted Readmission Risk — the model's estimated "
                "probability is at or above the selected decision threshold."
            )
        else:
            st.success(
                "Lower Predicted Readmission Risk — the model's estimated "
                "probability is below the selected decision threshold."
            )

        st.caption(
            "Class 1 means the estimated probability meets or exceeds the "
            "0.45 decision threshold; Class 0 means it is below the threshold. "
            "This is a retrospective academic model output, not a diagnosis, "
            "clinical recommendation, or validated care decision."
        )

    except Exception as exc:
        st.error(f"Prediction could not be generated: {exc}")


# ============================================================
# FOOTER
# ============================================================

st.divider()
st.caption(
    "Healthcare Readmission Prediction | Academic Portfolio Project | "
    "Retrospective model – not for clinical use."
)
