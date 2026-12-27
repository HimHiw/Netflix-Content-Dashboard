# Build the dashboard in Power BI

Do the parts in order. Save as `04_powerbi/netflix_dashboard.pbix`.

## 1. Load the data

1. In pgAdmin, run `04_powerbi_views.sql` in the `netflix_analytics` database.
2. In Power BI Desktop, go to **Home > Get data > More > PostgreSQL database**.
3. Server: `localhost`. Database: `netflix_analytics`. Mode: **Import**.
4. If it asks you to sign in, choose the **Database** tab and use `postgres` and your password.
5. If it warns that the connection is not encrypted, click **OK**. The database is on your own computer.
6. Tick the 5 views that start with `pbi_`, then click **Load**.

## 2. Add a date table

Go to **Modeling > New table** and paste:

```dax
Dates =
ADDCOLUMNS (
    CALENDAR ( DATE ( 2008, 1, 1 ), DATE ( 2021, 12, 31 ) ),
    "Year", YEAR ( [Date] ),
    "Month", FORMAT ( [Date], "MMM" ),
    "Month number", MONTH ( [Date] )
)
```

- Click the `Month` column, then **Sort by column > Month number**. Without this, months sort alphabetically.
- Right-click the table and choose **Mark as date table**, using `Date`.

## 3. Connect the tables

In **Model view**, drag to create these. Delete any other links that Power BI made by itself.

| From | To | Cardinality | Cross-filter direction |
|---|---|---|---|
| `Dates[Date]` | `pbi_titles[date_added]` | One to many | Single |
| `pbi_titles[show_id]` | `pbi_countries[show_id]` | One to many | **Both** |
| `pbi_titles[show_id]` | `pbi_genres[show_id]` | One to many | **Both** |
| `pbi_titles[show_id]` | `pbi_directors[show_id]` | One to many | **Both** |
| `pbi_titles[show_id]` | `pbi_cast[show_id]` | One to many | **Both** |

**Why "Both"?** Choosing a country has to filter the titles. With "Single", the filter only runs from titles to countries, so the country slicer would change nothing.

## 4. Create the measures

Use **Modeling > New measure**, one at a time.

```dax
Total titles = DISTINCTCOUNT ( pbi_titles[show_id] )
```
```dax
Movies = CALCULATE ( [Total titles], pbi_titles[type] = "Movie" )
```
```dax
TV shows = CALCULATE ( [Total titles], pbi_titles[type] = "TV Show" )
```
```dax
Movie share = DIVIDE ( [Movies], [Total titles] )
```
```dax
Average movie length = AVERAGE ( pbi_titles[duration_minutes] )
```
```dax
Average seasons = AVERAGE ( pbi_titles[seasons] )
```
```dax
Titles last year = CALCULATE ( [Total titles], DATEADD ( Dates[Date], -1, YEAR ) )
```
```dax
Yearly growth =
VAR ChosenYear = SELECTEDVALUE ( Dates[Year] )
RETURN
    IF (
        NOT ISBLANK ( ChosenYear ) && ChosenYear < 2021,
        DIVIDE ( [Total titles] - [Titles last year], [Titles last year] )
    )
```

`Yearly growth` leaves 2021 blank because the data stops on 25 September 2021.
Set `Movie share` and `Yearly growth` to **Percentage** with 1 decimal place.

**Check before you design.** Put these in cards:

| Measure | Should be |
|---|---|
| Total titles | 8,803 |
| Movies | 6,128 |
| TV shows | 2,675 |
| Movie share | 69.6% |
| Average movie length | 99.6 |
| Average seasons | 1.76 |

If they differ, look at the relationships first.

## 5. Apply the dark streaming look

1. Go to **View > Themes > Browse for themes** and pick `dark_streaming_theme.json`.
2. At the top of each page, add a text box with your project name.
3. Under it, add **Insert > Buttons > Navigator > Page navigator**. It works like a streaming app's menu.
4. Add slicers in one row: `type`, `country`, `genre`, `audience` and `Dates[Year]`. Use the **Dropdown** style.
5. Copy the slicers to the other pages and choose **Sync** when asked.

Do not add the Netflix logo or its official artwork. Use your own project name.

## 6. Build 3 pages

**Page 1: Overview**
- 5 cards: total titles, movies, TV shows, average movie length, average seasons
- Stacked column chart: X `Dates[Year]`, Y `Total titles`, Legend `pbi_titles[type]`
- Bar chart: `country` by `Total titles`, filtered to Top 10

**Page 2: Content**
- Bar chart: `genre` by `Total titles`, filtered to Top 10
- Bar chart: `rating` by `Total titles`
- Bar chart: `audience` by `Total titles`
- Column chart: `duration_minutes` in bins of 30, by `Total titles`
- Column chart: `seasons` by `Total titles`, filtered to TV shows

**Page 3: Countries and people**
- Map or filled map: `country` by `Total titles`. If maps are switched off, look under **Options > Security**.
- Bar chart: `actor` by `Total titles`, filtered to Top 10
- Bar chart: `director` by `Total titles`, filtered to Top 10
- Matrix: `country` in Rows, with `Total titles`, `Movie share` and `Average movie length`, filtered to India and United States

**Top 10 filter:** select the chart, open **Filters**, change the field to **Top N**, type 10, and drag `Total titles` into **By value**.

## 7. Final checks

- Choose India. Total titles should be 1,046 and TV shows 84.
- Clear the slicers and check that the total returns to 8,803.
- Adding up the countries gives more than 8,803, because one title can have several. The card is still right, because it counts each `show_id` once.
- Save screenshots of all 3 pages in `05_dashboard_images`.
