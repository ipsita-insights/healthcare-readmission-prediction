import os
import joblib

MODEL_PATH = os.path.join(
    "deployment_artifacts",
    "final_readmission_model.joblib"
)

model_bundle = joblib.load(MODEL_PATH)
model = model_bundle["model"]

preprocessor = model.named_steps["preprocessor"]

for transformer_name, transformer, columns in preprocessor.transformers_:

    if transformer_name == "remainder":
        continue

    print(f"\n{'='*60}")
    print(f"TRANSFORMER: {transformer_name}")
    print(f"{'='*60}")

    encoder = transformer.named_steps.get("encoder")

    if encoder is not None:

        for column, categories in zip(columns, encoder.categories_):

            print(f"\n{column}:")
            print(list(categories))