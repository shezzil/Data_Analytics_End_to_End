#  End-to-End Data Project: Kaggle API to SQL Server Analysis

This project demonstrates a complete ETL + Analysis pipeline:
- Data pulled from Kaggle
- Cleaned with Python (Pandas)
- Loaded into SQL Server
- Analyzed using advanced SQL

---

##  Project Pipeline

![alt text](image-1.png)

---

##  Tools & Technologies

- Python (Pandas, SQLAlchemy)
- Kaggle API
- SQL Server (ODBC Driver 17)
- SQL (CTEs, Aggregations, Window Functions)

---

##  Data Preparation (Python)

```python
import pandas as pd
import sqlalchemy as sal

# Create engine and connect
engine = sal.create_engine('mssql://WINDELL-PRU6S9J\\SQLEXPRESS/master?driver=ODBC+DRIVER+17+FOR+SQL+SERVER')
conn = engine.connect()

# Load and clean dataset
df = pd.read_csv('orders.csv', na_values=['Not Available','unknown'])
df.columns = df.columns.str.lower().str.replace(' ', '_')
df['discount'] = df['list_price'] * df['discount_percent'] * 0.01
df['sale_price'] = df['list_price'] - df['discount']
df['profit'] = df['sale_price'] - df['cost_price']
df['order_date'] = pd.to_datetime(df['order_date'], format="%Y-%m-%d")

# Upload to SQL Server
df.to_sql('df_orders', con=conn, index=False, if_exists='append')
