# Diabetes Cohort Analysis & Predictive Modelling

## ULB / HeLSci | 2026 | Completed Capstone Project

### 1. Project Overview

This capstone project explores a simulated diabetes cohort of 1,500 patients across 24 Belgian care centres, combining data management, business intelligence, statistical analysis, machine learning and model explainability.

### 2. Project Objectives

- Prepare, clean and validate healthcare data.

- Explore patient data through interactive visualisations.

- Conduct statistical analyses and hypothesis testing.

- Develop, optimise and compare predictive classification models.

- Interpret model predictions using explainable AI techniques.

### 3. Dataset

- 1,500 simulated patients

- 24 Belgian care centres

- Simulated healthcare data

### 4. Tools & Technologies

| Technology | Application |
|---|---|
| SQL | Relational queries and data preparation |
| Power BI | Interactive dashboards and data visualisation |
| R | Statistical analysis and hypothesis testing |
| Python | Machine learning and predictive modelling |
| XGBoost | Optimised classification model |
| SHAP | Model interpretation and explainability |

### 5. Methodology

#### Data Preparation & SQL

- Relational SQL queries

- Data cleaning

- Cross-tool data quality checks

#### Business Intelligence – Power BI

- Interactive dashboards

- Exploratory data visualisation

#### Statistical Analysis – R

- Hypothesis testing

- Linear regression

- Logistic regression

#### Predictive Modelling – Python

Classification models were developed, optimised and compared using Logistic Regression and XGBoost.

##### Logistic Regression - Feature Coefficients

Analysis of the leading model coefficients to examine the direction and magnitude of feature associations with the predicted outcome.

![Top 10 Coefficients](images/top10_coefficients.png)

##### XGBoost & Hyperparameter tuning
Development and optimisation of the XGBoost classification model through hyperparameter tuning.

##### Cross-validation
Cross-validation was used to assess model performance and generalisability.

##### Model evaluation and comparison

Comparison of classification performance using confusion matrices for the three model configurations.
[View Model Performance Comparison](Python/nom_du_notebook.ipynb)

**Logistic Regression - confusion Matrix**
![Logistic Regression](images/Matrice_confusion_Rl.png)

**Baseline XGBoost - Confusion Matrix**
![XGBoost](images/matrice_confusion_XGB.png)

**Optimised XGBoost - Confusion Matrix**
![Optimised XGBoost](images/matrice_confusion_XGB_Opt.png)

---

#### Model Explainability
SHAP (SHapley Additive exPlanations) was used to interpret model predictions and examine the contributions of input variables.
#### Global Feature Importance
The SHAP bar plot summarises the overall importance of input features based on their mean absolute SHAP values.
![SHAP Barplot](images/SHAP_Barplot.png)

The SHAP beeswarm plot illustrates the distribution, magnitude and direction of feature contributions across observations.
![SHAP Beeswarm](images/SHAP_Beeswarm.png)

#### Feature Contributions and Dependance Analysis
SHAP dependence plots examine the relationship between individual feature values and their contributions to model predictions.

**FTO Feature Analysis**
![SHAP FTO](images/SHAP_Scatter_FTO.png)

**IRS1 Feature Analysis**
![SHAP IRS1](images/SHAP_Scatter_IRS1.png)

#### Individual Prediction Explainability
The SHAP waterfall plot illustrates how individual feature contributions move a prediction from the model's baseline value to its final output.

![SHAP Waterfall](images/SHAP_Waterfall.png)


### 6. Key Skills Demonstrated

- Healthcare Data Analytics

- Data Cleaning & Quality Assurance

- Business Intelligence

- Statistical Modelling

- Machine Learning

- Explainable AI (XAI)

- Cross-tool Analytical Workflows

### 7. Academic Context

Completed as part of the ULB / HeLSci programme in 2026, demonstrating an end-to-end healthcare data analysis and predictive modelling workflow using simulated patient data.
