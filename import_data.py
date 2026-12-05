import csv
import sqlite3
from pathlib import Path

csv_file = Path('sweet_shop_sales.csv')
db_file = Path('sweet_shop.db')

with csv_file.open('r', encoding='utf-8-sig', newline='') as f:
    rows = list(csv.DictReader(f))

with sqlite3.connect(db_file) as conn:
    conn.execute('DROP TABLE IF EXISTS SweetShopSales')
    conn.execute('''CREATE TABLE SweetShopSales (
        Sale_ID TEXT PRIMARY KEY,
        Sale_Date TEXT,
        Shop_Location TEXT,
        Product TEXT,
        Category TEXT,
        Units_Sold INTEGER,
        Unit_Price REAL,
        Discount_Pct REAL,
        Payment_Method TEXT,
        Customer_Rating INTEGER
    )''')
    conn.executemany('''INSERT INTO SweetShopSales VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)''', [
        (r['Sale_ID'], r['Sale_Date'], r['Shop_Location'], r['Product'], r['Category'],
         int(r['Units_Sold']), float(r['Unit_Price'].replace('£','').strip()), float(r['Discount_Pct'].replace('%','').strip()) / 100,
         r['Payment_Method'], int(r['Customer_Rating']) if r['Customer_Rating'] else None)
        for r in rows
    ])
    conn.commit()

print(f'Imported {len(rows)} rows into {db_file}')
