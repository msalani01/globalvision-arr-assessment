import os
import pandas as pd
from sqlalchemy import create_engine
import matplotlib.pyplot as plt
import matplotlib.dates as mdates
from dotenv import load_dotenv

# 1. Database Connection Configuration
# Load environment variables from the .env file
load_dotenv()

# Extracting credentials safely from environment variables
DB_USER = os.getenv('DB_USER')
DB_PASS = os.getenv('DB_PASS')
DB_HOST = os.getenv('DB_HOST', 'localhost')
DB_PORT = os.getenv('DB_PORT', '5432')
DB_NAME = os.getenv('DB_NAME')

# Dynamically construct the Database URI
DB_URI = f'postgresql://{DB_USER}:{DB_PASS}@{DB_HOST}:{DB_PORT}/{DB_NAME}'
engine = create_engine(DB_URI)

# 2. Data Extraction
# Selecting 'total_arr' and aliasing it to 'arr_usd' for consistency
query = "SELECT month_date, total_arr as arr_usd FROM public.int_monthly_revenue"
df = pd.read_sql(query, engine)

# 3. Data Transformation & Aggregation
# Ensure date format and aggregate by month to prevent duplicate plotting points
df['month_date'] = pd.to_datetime(df['month_date'])
monthly_arr = df.groupby('month_date')['arr_usd'].sum().reset_index()

# 4. Data Visualization
plt.figure(figsize=(16, 8))

plt.plot(
    monthly_arr['month_date'], 
    monthly_arr['arr_usd'], 
    marker='o', 
    markersize=3, 
    linestyle='-', 
    color='#1f77b4',
    linewidth=1.5,
    label='Monthly ARR'
)

# --- ADVANCED X-AXIS SEQUENTIAL FORMATTING ---
# Set major ticks every 3 months and minor ticks every month for better readability
ax = plt.gca()
ax.xaxis.set_major_locator(mdates.MonthLocator(interval=3))
ax.xaxis.set_major_formatter(mdates.DateFormatter('%b %Y'))
ax.xaxis.set_minor_locator(mdates.MonthLocator(interval=1))

# 5. Aesthetics & Labelling
plt.xticks(rotation=45, ha='right', fontsize=9)
plt.title('GlobalVision: Sequential ARR Evolution (Detailed Monthly Grain)', fontsize=16, pad=20)
plt.xlabel('Sequential Timeline', fontsize=12)
plt.ylabel('Total ARR (USD)', fontsize=12)

# Grid configuration for better data tracking
plt.grid(True, which='major', linestyle='-', alpha=0.5)
plt.grid(True, which='minor', linestyle=':', alpha=0.3)

plt.tight_layout()

# 6. Output Generation
# Save the chart as a high-resolution image for the final report
plt.savefig('arr_evolution_sequential.png', dpi=300)
plt.show()

print("Chart updated successfully with sequential monthly data and saved as 'arr_evolution_sequential.png'.")