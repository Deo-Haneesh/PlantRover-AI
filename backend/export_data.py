"""
PlantRover AI - Data Export Tool
Exports all readings to CSV file
"""

import sqlite3
import csv
from datetime import datetime
from pathlib import Path

DB_PATH = Path(__file__).parent / "data" / "plantrover.db"

print("=" * 60)
print("PlantRover AI - Data Export")
print("=" * 60)

# Connect to database
conn = sqlite3.connect(DB_PATH)
cursor = conn.cursor()

# Get all readings
cursor.execute("SELECT * FROM readings ORDER BY id DESC")
rows = cursor.fetchall()

# Create filename with timestamp
filename = f"readings_export_{datetime.now().strftime('%Y%m%d_%H%M%S')}.csv"

# Write to CSV
with open(filename, 'w', newline='') as f:
    writer = csv.writer(f)
    writer.writerow(['ID', 'Timestamp', 'Soil %', 'Temp °C', 'Humidity %', 'Distance cm', 'Source'])
    writer.writerows(rows)

print(f"\n✓ Exported {len(rows)} readings to: {filename}")
print(f"  Location: {Path.cwd() / filename}")

conn.close()

print("\n" + "=" * 60)
print("Open the CSV file in Excel or Google Sheets!")
print("=" * 60 + "\n")
