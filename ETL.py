import pandas as pd

df = pd.read_csv('London_properties.csv')
print(df.shape)
print(df.columns)

df.columns= df.columns.str.strip().str.lower().str.replace(' ', '_', regex=False)
#print(df.columns)

df = df.rename(columns={"price_(£)": "price_gbp", "neighborhood": "area_name"})
#print(df.columns)

df["price_gbp"] = df["price_gbp"].astype(float)
#print(df["price_gbp"].dtype)

df["garden"] = df["garden"].map({"Yes": True, "No": False})
df["garage"] = df["garage"].map({"Yes": True, "No": False})
#print(df["garden"].value_counts())
#print(df["garage"].value_counts())

areas_df = pd.DataFrame({"area_name": sorted(df["area_name"].unique())})
#print(areas_df)

areas_df.insert(0, "area_id", range(1, len(areas_df) + 1))
#print(areas_df)

stats = df.groupby("area_name")["price_gbp"].agg(average_price="mean", property_count="count", total_value="sum",).reset_index()
areas_df = areas_df.merge(stats, on="area_name")
areas_df["average_price"] = areas_df["average_price"].round(2)
#print(areas_df)

area_map = dict(zip(areas_df["area_name"], areas_df["area_id"]))
df["area_id"] = df["area_name"].replace(area_map).astype(int)
#print(df["area_id"].value_counts().sort_index())

properties_df = df.drop(columns="area_name")
properties_df.insert(0, "property_id", range(1, len(properties_df) + 1))
properties_df = properties_df[[
    "property_id", "area_id", "address", "bedrooms", "bathrooms",
    "square_meters", "building_age", "garden", "garage", "floors",
    "property_type", "heating_type", "balcony", "interior_style",
    "view", "materials", "building_status", "price_gbp",
]]
#print(properties_df.shape)
#print(properties_df.columns)

from getpass import getpass
from sqlalchemy import create_engine

password = input("PostgreSQL password: ")
engine = create_engine(
    "postgresql+psycopg2://postgres:"
    + password
    + "@localhost:5432/London_properties"
)

areas_df.to_sql("areas_new", engine, if_exists="replace", index=False)
properties_df.to_sql("properties_new", engine, if_exists="replace", index=False)

print(pd.read_sql("SELECT COUNT(*) FROM areas_new", engine))
print(pd.read_sql("SELECT COUNT(*) FROM properties_new", engine))
