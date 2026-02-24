import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

# Load dataset
df = pd.read_csv("customer_feature_table.csv")

# Clean column names
df.columns = df.columns.str.strip()

print("\nColumns in dataset:")
print(df.columns)

print("\nFirst 5 rows:")
print(df.head())

print("\nDataset Info:")
print(df.info())

print("\nSummary Statistics:")
print(df.describe())

# ------------------------------
# Convert date column
# ------------------------------
df["last_purchase_date"] = pd.to_datetime(df["last_purchase_date"])

# ------------------------------
# Revenue Distribution
# ------------------------------
plt.figure(figsize=(8,5))
sns.histplot(df["monetary_value"], bins=50)
plt.title("Monetary Value Distribution")
plt.xlabel("Monetary Value")
plt.ylabel("Count")
plt.show()

# ------------------------------
# Review Score Distribution
# ------------------------------
plt.figure(figsize=(8,5))
sns.countplot(x="avg_review_score", data=df)
plt.title("Review Score Distribution")
plt.show()

# ------------------------------
# Correlation Heatmap
# ------------------------------
plt.figure(figsize=(10,6))
sns.heatmap(df.corr(numeric_only=True), annot=True, cmap="coolwarm")
plt.title("Correlation Matrix")
plt.show()
# ------------------------------
# Professional RFM Scoring
# ------------------------------

# Recency (lower is better → reverse rank)
df['R_score'] = df['recency_days'].rank(method='first', ascending=True)
df['R_score'] = pd.qcut(df['R_score'], 4, labels=[4,3,2,1])

# Frequency (higher is better)
df['F_score'] = df['frequency'].rank(method='first', ascending=True)
df['F_score'] = pd.qcut(df['F_score'], 4, labels=[1,2,3,4])

# Monetary (higher is better)
df['M_score'] = df['monetary_value'].rank(method='first', ascending=True)
df['M_score'] = pd.qcut(df['M_score'], 4, labels=[1,2,3,4])

# Convert to string
df['R_score'] = df['R_score'].astype(str)
df['F_score'] = df['F_score'].astype(str)
df['M_score'] = df['M_score'].astype(str)

# Combine scores
df['RFM_Score'] = df['R_score'] + df['F_score'] + df['M_score']

print("\nTop RFM Customers:")
print(df[['customer_id','recency_days','frequency','monetary_value','RFM_Score']].head())

# ------------------------------
# KMeans Customer Segmentation
# ------------------------------

from sklearn.preprocessing import StandardScaler
from sklearn.cluster import KMeans

# Select useful features
features = df[['recency_days', 'monetary_value', 'avg_review_score']].copy()

# Handle missing review scores
features['avg_review_score'] = features['avg_review_score'].fillna(features['avg_review_score'].mean())

# Scale data
scaler = StandardScaler()
scaled_features = scaler.fit_transform(features)

# Apply KMeans
kmeans = KMeans(n_clusters=4, random_state=42, n_init=10)
df['Segment'] = kmeans.fit_predict(scaled_features)

print("\nSegment Distribution:")
print(df['Segment'].value_counts())

# Visualize Segments
import matplotlib.pyplot as plt

plt.figure(figsize=(8,5))
plt.scatter(df['recency_days'], df['monetary_value'], c=df['Segment'])
plt.xlabel("Recency Days")
plt.ylabel("Monetary Value")
plt.title("Customer Segmentation")
plt.show()

print("\nSegment Analysis (Mean Values):")
segment_analysis = df.groupby('Segment')[[
    'recency_days',
    'monetary_value',
    'avg_review_score',
    'avg_delivery_days'
]].mean()

print(segment_analysis)

# ------------------------------
# Export Final Segmented Dataset
# ------------------------------

df.to_csv("segmented_customers_final.csv", index=False)

print("\nFinal dataset exported successfully!")