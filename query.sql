import sqlite3
import pandas as pd
import os

# Connect to database
conn = sqlite3.connect('A:\\ajay\\Labmentix_Internship\\Game_Project_8\\Game_Analysis.db')

# Create output directory
output_dir = 'A:\\ajay\\Labmentix_Internship\\Game_Project_8\\EDA_Results\\'
os.makedirs(output_dir, exist_ok=True)

# SQL queries for 30 EDA questions
queries = {
    "q1_top_rated_games": """
        SELECT Title, Team, Genres, Rating
        FROM games_cleaned
        ORDER BY Rating DESC
        LIMIT 10
    """,
    "q2_devs_highest_ratings": """
        SELECT Team, AVG(Rating) as Avg_Rating
        FROM games_cleaned
        GROUP BY Team
        ORDER BY Avg_Rating DESC
        LIMIT 10
    """,
    "q3_most_common_genres": """
        SELECT Genres, COUNT(*) as Game_Count
        FROM games_cleaned
        GROUP BY Genres
        ORDER BY Game_Count DESC
        LIMIT 10
    """,
    "q4_backlogs_vs_wishlist": """
        SELECT Title, Backlogs, Wishlist, (Backlogs / NULLIF(Wishlist, 0)) as Backlog_Wishlist_Ratio
        FROM games_cleaned
        WHERE Wishlist > 0
        ORDER BY Backlog_Wishlist_Ratio DESC
        LIMIT 10
    """,
    "q5_release_trend": """
        SELECT strftime('%Y', Release_Date) as Year, COUNT(*) as Releases
        FROM games_cleaned
        GROUP BY Year
        ORDER BY Year
    """,
    "q6_rating_distribution": """
        SELECT ROUND(Rating, 1) as Rating_Bin, COUNT(*) as Game_Count
        FROM games_cleaned
        GROUP BY Rating_Bin
        ORDER BY Rating_Bin
    """,
    "q7_top_wishlisted": """
        SELECT Title, Wishlist
        FROM games_cleaned
        ORDER BY Wishlist DESC
        LIMIT 10
    """,
    "q8_avg_plays_per_genre": """
        SELECT Genres, AVG(Plays) as Avg_Plays
        FROM games_cleaned
        GROUP BY Genres
        ORDER BY Avg_Plays DESC
        LIMIT 10
    """,
    "q9_dev_productivity_impact": """
        SELECT Team, COUNT(*) as Game_Count, AVG(Rating) as Avg_Rating
        FROM games_cleaned
        GROUP BY Team
        ORDER BY Game_Count DESC, Avg_Rating DESC
        LIMIT 10
    """,
    "q10_region_most_sales": """
        SELECT 
            SUM(NA_Sales) as NA_Total,
            SUM(EU_Sales) as EU_Total,
            SUM(JP_Sales) as JP_Total,
            SUM(Other_Sales) as Other_Total
        FROM vgsales_cleaned
    """,
    "q11_best_selling_platforms": """
        SELECT Platform, SUM(Global_Sales) as Total_Sales
        FROM vgsales_cleaned
        GROUP BY Platform
        ORDER BY Total_Sales DESC
        LIMIT 10
    """,
    "q12_sales_release_trend": """
        SELECT Year, COUNT(*) as Releases, SUM(Global_Sales) as Total_Sales
        FROM vgsales_cleaned
        GROUP BY Year
        ORDER BY Year
    """,
    "q13_top_publishers_sales": """
        SELECT Publisher, SUM(Global_Sales) as Total_Sales
        FROM vgsales_cleaned
        GROUP BY Publisher
        ORDER BY Total_Sales DESC
        LIMIT 10
    """,
    "q14_top_bestsellers": """
        SELECT Title, Global_Sales
        FROM vgsales_cleaned
        ORDER BY Global_Sales DESC
        LIMIT 10
    """,
    "q15_regional_sales_platform": """
        SELECT Platform, 
               SUM(NA_Sales) as NA_Sales, 
               SUM(EU_Sales) as EU_Sales, 
               SUM(JP_Sales) as JP_Sales, 
               SUM(Other_Sales) as Other_Sales
        FROM vgsales_cleaned
        GROUP BY Platform
        ORDER BY SUM(Global_Sales) DESC
        LIMIT 10
    """,
    "q16_market_evolution_platform": """
        SELECT Year, Platform, SUM(Global_Sales) as Total_Sales
        FROM vgsales_cleaned
        GROUP BY Year, Platform
        ORDER BY Year, Total_Sales DESC
    """,
    "q17_regional_genre_preferences": """
        SELECT Genre, 
               SUM(NA_Sales) as NA_Sales, 
               SUM(EU_Sales) as EU_Sales, 
               SUM(JP_Sales) as JP_Sales, 
               SUM(Other_Sales) as Other_Sales
        FROM vgsales_cleaned
        GROUP BY Genre
        ORDER BY SUM(Global_Sales) DESC
    """,
    "q18_yearly_sales_region": """
        SELECT Year, 
               SUM(NA_Sales) as NA_Sales, 
               SUM(EU_Sales) as EU_Sales, 
               SUM(JP_Sales) as JP_Sales, 
               SUM(Other_Sales) as Other_Sales
        FROM vgsales_cleaned
        GROUP BY Year
        ORDER BY Year
    """,
    "q19_avg_sales_publisher": """
        SELECT Publisher, AVG(Global_Sales) as Avg_Sales
        FROM vgsales_cleaned
        GROUP BY Publisher
        ORDER BY Avg_Sales DESC
        LIMIT 10
    """,
    "q20_top_games_per_platform": """
        SELECT Platform, Title, Global_Sales
        FROM (
            SELECT Platform, Title, Global_Sales,
                   ROW_NUMBER() OVER (PARTITION BY Platform ORDER BY Global_Sales DESC) as Rank
            FROM vgsales_cleaned
        ) ranked
        WHERE Rank <= 5
    """,
    "q21_genres_most_sales": """
        SELECT g.Genres, SUM(v.Global_Sales) as Total_Sales
        FROM games_cleaned g
        INNER JOIN vgsales_cleaned v ON g.Title = v.Title
        GROUP BY g.Genres
        ORDER BY Total_Sales DESC
        LIMIT 10
    """,
    "q22_rating_vs_sales": """
        SELECT g.Title, g.Rating, SUM(v.Global_Sales) as Total_Sales
        FROM games_cleaned g
        INNER JOIN vgsales_cleaned v ON g.Title = v.Title
        GROUP BY g.Title, g.Rating
        ORDER BY Total_Sales DESC
        LIMIT 10
    """,
    "q23_wishlist_vs_sales": """
        SELECT g.Title, g.Wishlist, SUM(v.Global_Sales) as Total_Sales
        FROM games_cleaned g
        INNER JOIN vgsales_cleaned v ON g.Title = v.Title
        GROUP BY g.Title, g.Wishlist
        ORDER BY g.Wishlist DESC
        LIMIT 10
    """,
    "q24_top_rated_high_sales": """
        SELECT g.Title, g.Rating, SUM(v.Global_Sales) as Total_Sales
        FROM games_cleaned g
        INNER JOIN vgsales_cleaned v ON g.Title = v.Title
        WHERE g.Rating > 4.0 AND v.Global_Sales > 10
        ORDER BY Total_Sales DESC
        LIMIT 10
    """,
    "q25_most_played_sales": """
        SELECT g.Title, g.Plays, SUM(v.Global_Sales) as Total_Sales
        FROM games_cleaned g
        INNER JOIN vgsales_cleaned v ON g.Title = v.Title
        GROUP BY g.Title, g.Plays
        ORDER BY g.Plays DESC
        LIMIT 10
    """,
    "q26_dev_impact_sales_ratings": """
        SELECT g.Team, AVG(g.Rating) as Avg_Rating, SUM(v.Global_Sales) as Total_Sales
        FROM games_cleaned g
        INNER JOIN vgsales_cleaned v ON g.Title = v.Title
        GROUP BY g.Team
        ORDER BY Total_Sales DESC
        LIMIT 10
    """,
    "q27_regional_sales_wishlist_genre": """
        SELECT g.Genres, 
               SUM(g.Wishlist) as Total_Wishlist,
               SUM(v.NA_Sales) as NA_Sales, 
               SUM(v.EU_Sales) as EU_Sales, 
               SUM(v.JP_Sales) as JP_Sales, 
               SUM(v.Other_Sales) as Other_Sales
        FROM games_cleaned g
        INNER JOIN vgsales_cleaned v ON g.Title = v.Title
        GROUP BY g.Genres
        ORDER BY SUM(v.Global_Sales) DESC
        LIMIT 10
    """,
    "q28_backlogs_vs_sales": """
        SELECT g.Title, g.Backlogs, SUM(v.Global_Sales) as Total_Sales
        FROM games_cleaned g
        INNER JOIN vgsales_cleaned v ON g.Title = v.Title
        GROUP BY g.Title, g.Backlogs
        ORDER BY g.Backlogs DESC
        LIMIT 10
    """,
    "q29_high_engagement_sales": """
        SELECT g.Title, g.Playing, SUM(v.Global_Sales) as Total_Sales
        FROM games_cleaned g
        INNER JOIN vgsales_cleaned v ON g.Title = v.Title
        GROUP BY g.Title, g.Playing
        ORDER BY g.Playing DESC
        LIMIT 10
    """,
    "q30_yearly_ratings_sales": """
        SELECT v.Year, AVG(g.Rating) as Avg_Rating, SUM(v.Global_Sales) as Total_Sales
        FROM games_cleaned g
        INNER JOIN vgsales_cleaned v ON g.Title = v.Title
        GROUP BY v.Year
        ORDER BY v.Year
    """
}

# Execute queries and save to CSV
for q_name, query in queries.items():
    try:
        df = pd.read_sql_query(query, conn)
        df.to_csv(f'{output_dir}{q_name}.csv', index=False)
        print(f"Saved {q_name} to {output_dir}{q_name}.csv")
    except Exception as e:
        print(f"Error in {q_name}: {str(e)}")

# Close connection
conn.close()
