import pandas as pd
import sqlite3

# Connect to SQLite database (creates Game_Analysis.db)
conn = sqlite3.connect('A:\\ajay\\Labmentix_Internship\\Game_Project_8\\Game_Analysis.db')
cursor = conn.cursor()

# Create table for games_cleaned
cursor.execute('''
CREATE TABLE IF NOT EXISTS games_cleaned (
    Title TEXT,
    Release_Date DATE,
    Team TEXT,
    Rating REAL,
    Times_Listed REAL,
    Number_of_Reviews REAL,
    Genres TEXT,
    Plays REAL,
    Playing REAL,
    Backlogs REAL,
    Wishlist REAL
)
''')

# Create table for vgsales_cleaned
cursor.execute('''
CREATE TABLE IF NOT EXISTS vgsales_cleaned (
    Title TEXT,
    Platform TEXT,
    Year INTEGER,
    Genre TEXT,
    Publisher TEXT,
    NA_Sales REAL,
    EU_Sales REAL,
    JP_Sales REAL,
    Other_Sales REAL,
    Global_Sales REAL
)
''')

# Load CSV files
games_df = pd.read_csv('A:\\ajay\\Labmentix_Internship\\Game_Project_8\\games_cleaned.csv')
vgsales_df = pd.read_csv('A:\\ajay\\Labmentix_Internship\\Game_Project_8\\vgsales_cleaned.csv')

# Set correct data types
games_df['Release Date'] = pd.to_datetime(games_df['Release Date'], errors='coerce')
games_df[['Rating', 'Times Listed', 'Number of Reviews', 'Plays', 'Playing', 'Backlogs', 'Wishlist']] = games_df[['Rating', 'Times Listed', 'Number of Reviews', 'Plays', 'Playing', 'Backlogs', 'Wishlist']].astype(float)
games_df[['Title', 'Team', 'Genres']] = games_df[['Title', 'Team', 'Genres']].astype(str)

vgsales_df['Year'] = vgsales_df['Year'].astype(int)
vgsales_df[['NA_Sales', 'EU_Sales', 'JP_Sales', 'Other_Sales', 'Global_Sales']] = vgsales_df[['NA_Sales', 'EU_Sales', 'JP_Sales', 'Other_Sales', 'Global_Sales']].astype(float)
vgsales_df[['Title', 'Platform', 'Genre', 'Publisher']] = vgsales_df[['Title', 'Platform', 'Genre', 'Publisher']].astype(str)

# Load data into tables
games_df.to_sql('games_cleaned', conn, if_exists='replace', index=False)
vgsales_df.to_sql('vgsales_cleaned', conn, if_exists='replace', index=False)

# Save and close
conn.commit()
conn.close()

print("Created Game_Analysis.db and loaded data successfully")
