📊 AI-Driven Telecom Customer Churn Prediction System
🧠 Project Overview

This project is an AI-driven end-to-end analytics and machine learning solution designed to predict customer churn in the telecom sector. The goal is to help businesses identify high-risk customers and implement proactive retention strategies through data-driven insights.

It integrates SQL, Python, and Power BI for data handling, predictive modeling, and visualization — delivering actionable intelligence for business decision-making.

🚀 Key Features

🗃 SQL-based Data Engineering: Data cleaning, transformation, and feature engineering in MySQL.

🤖 Machine Learning Model: Logistic Regression model trained in Python to predict churn probability.

📈 Interactive Power BI Dashboard: Executive KPIs, dynamic slicers, and churn probability insights for stakeholders.

📊 Churn Segmentation: Categorization by contract type, payment method, and tenure buckets.

🎯 Actionable Recommendations: AI-generated customer retention strategies such as discount offers and incentives.

🛠 Tools & Technologies
Category	Tools
Database	MySQL
Programming	Python (Pandas, NumPy, Scikit-learn, Seaborn, Matplotlib)
Visualization	Power BI
Model	Logistic Regression
Storage & Export	CSV, Joblib
📂 Project Workflow
1️⃣ Data Preparation (SQL)

Imported the raw customer dataset into MySQL.

Cleaned missing values and handled data type conversions (e.g., TotalCharges).

Created a structured dataset with derived features such as tenure_bucket, num_streaming_services, and payment_auto_flag.

Generated aggregated churn metrics by contract type, payment method, and tenure.

2️⃣ Machine Learning (Python)

Connected Python to the MySQL database using mysql.connector.

Performed exploratory data analysis (EDA) and feature scaling.

Built and trained a Logistic Regression model for churn prediction.

Evaluated the model using ROC-AUC, confusion matrix, and classification report.

Generated churn probability scores and recommendations for each customer.

3️⃣ Business Intelligence (Power BI)

Exported model predictions to CSV for Power BI integration.

Designed a professional dashboard with:

KPIs: Total Customers, Churned Customers, Churn Rate (%)

Slicers: Contract Type, Payment Method, Churn Status

Visuals: Churn Probability by Contract Type, High-Risk Customer Segments

Delivered an executive-ready dashboard aligned with Deloitte’s analytical standards.

📊 Power BI Dashboard Highlights

Churn Overview: Displays key metrics and churn rate trends.

Customer Segmentation: Breakdown by tenure, payment, and contract types.

AI Insights: Lists high-risk customers with recommended retention actions.

 Machine Learning Model

Algorithm: Logistic Regression

Performance Metric: ROC-AUC Score

Output: Customer-level churn probability (churn_prob) and recommended actions.

Example Recommendation Logic:

churn_prob ≥ 0.8 → Priority discount + retention call

0.6 ≤ churn_prob < 0.8 → Offer 10% discount or contract incentive

0.4 ≤ churn_prob < 0.6 → Send targeted email
Results & Insights

Identified key churn drivers such as month-to-month contracts, electronic check payments, and high monthly charges.

Achieved ROC-AUC score of ~0.85, demonstrating strong predictive capability.

Enabled data-driven retention strategy recommendations for high-risk customers.

💡 Business Impact

This solution empowers telecom companies to:

Predict churn with high accuracy.

Reduce customer attrition using AI-driven insights.

Improve retention campaign effectiveness by 20–30%.

Support strategic decision-making with Power BI visualizations.

🧰 Future Enhancements

Implement XGBoost or Random Forest models for higher accuracy.

Add real-time churn prediction through API integration.

Enable automated email campaigns for customer retention.
