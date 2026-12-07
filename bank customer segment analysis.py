# loading data 
import pandas as pd
from sqlalchemy import create_engine
from urllib.parse import quote_plus
from sqlalchemy import create_engine

password = quote_plus("Abhi@2006")
engine = create_engine(
    f"postgresql+psycopg://postgres:{password}@localhost:5432/Banking"
)
df = pd.read_sql(
    "SELECT * FROM banking_transactions",
    engine
)



print(df.head())
print(df.shape)

# Create Customer-Level Dataset
df['transaction_date'] = pd.to_datetime(df['transaction_date'])

analysis_date = df['transaction_date'].max() + pd.Timedelta(days=1)

customer_df = df.groupby('customer_id').agg({
    'transaction_date':'max',
    'transaction_id':'count',
    'transaction_amount':'sum',
    'account_balance':'mean',
    'credit_score':'mean',
    'has_loan':'max',
    'emi_amount':'max',
    'is_fraud':'sum'
}).reset_index()

customer_df.columns = [
    'customer_id',
    'last_transaction_date',
    'transaction_frequency',
    'total_transaction_amount',
    'avg_account_balance',
    'avg_credit_score',
    'has_loan',
    'max_emi_amount',
    'fraud_transactions'
]

customer_df['recency_days'] = (
    analysis_date -
    customer_df['last_transaction_date']
).dt.days

customer_df.head()

# Create RFM Scores
customer_df['R'] = pd.qcut(
    customer_df['recency_days'],
    5,
    labels=[5,4,3,2,1]
)

customer_df['F'] = pd.qcut(
    customer_df['transaction_frequency'],
    5,
    labels=[1,2,3,4,5]
)

customer_df['M'] = pd.qcut(
    customer_df['total_transaction_amount'],
    5,
    labels=[1,2,3,4,5]
)

customer_df['R'] = customer_df['R'].astype(int)
customer_df['F'] = customer_df['F'].astype(int)
customer_df['M'] = customer_df['M'].astype(int)

customer_df['RFM_SCORE'] = (
    customer_df['R'] +
    customer_df['F'] +
    customer_df['M']
)
#Create Customer Segments
def segment(x):

    if x >= 13:
        return "Champions"

    elif x >= 10:
        return "Loyal Customers"

    elif x >= 8:
        return "Potential Loyalists"

    elif x >= 6:
        return "Regular Customers"

    else:
        return "At Risk"


customer_df['segment'] = (
    customer_df['RFM_SCORE']
    .apply(segment)
)

# K-Means Segmentation
from sklearn.preprocessing import StandardScaler
from sklearn.cluster import KMeans

features = customer_df[
    [
        'recency_days',
        'transaction_frequency',
        'total_transaction_amount',
        'avg_account_balance',
        'avg_credit_score'
    ]
]

scaler = StandardScaler()

scaled_data = scaler.fit_transform(features)

kmeans = KMeans(
    n_clusters=4,
    random_state=42
)

customer_df['cluster'] = (
    kmeans.fit_predict(scaled_data)
)

# Cluster Summary
cluster_summary = customer_df.groupby(
    'cluster'
).agg(
    Customers=('customer_id','count'),
    Avg_Value=('total_transaction_amount','mean'),
    Avg_Balance=('avg_account_balance','mean'),
    Avg_Frequency=('transaction_frequency','mean'),
    Avg_CreditScore=('avg_credit_score','mean')
)

print(cluster_summary)

# Save File for Power BI
customer_df.to_csv(
    "customer_segmentation_results.csv",
    index=False
)

print("Export Completed")

