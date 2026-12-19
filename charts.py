import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("London_properties.csv")
avg_price = df.groupby("Neighborhood")["Price (£)"].mean().sort_values()


plt.figure(figsize=(10, 6))
plt.barh(avg_price.index, avg_price.values, color="#2f6f8f")
plt.title("Average property price by area (GBP)")
plt.xlabel("Average price (GBP)")
plt.tight_layout()
plt.savefig("avg-price-by-area.png", dpi=150)
plt.show()

df["price_per_m2"] = df["Price (£)"] / df["Square Meters"]
average_price_per_m2 = df.groupby("Neighborhood")["price_per_m2"].mean().sort_values()
plt.figure(figsize=(10, 6))
plt.barh(average_price_per_m2.index, average_price_per_m2.values, color="#2f6f8f")
plt.title("Average price per m2 by area (GBP)")
plt.xlabel("Average price per m2 (GBP)")
plt.tight_layout()
plt.savefig("avg-price-per-m2.png", dpi=150)
plt.show()


