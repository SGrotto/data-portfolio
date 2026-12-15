## Project: How big is Paris's "hotel-like" Airbnb market?

**Question.** Of ~77,000 Paris Airbnb listings, how many entire homes are rented
more than the 90 nights a year allowed for a main residence, and where are they?

**Key findings**
- At least 5,000, and probably around 13,000, Paris entire homes are rented like hotels: more than about 90 nights a year. That's about 1 in 5 of the 68,333 entire homes listed.
- The range comes from one unknown: we see guest reviews, not nights, so we assume how often guests review (baseline: 1 stay in 2) and how long they stay (baseline: 3.8 nights). Under the most cautious assumptions, the count is still 5,126.
- Intensity is central, volume is not: up to 1 in 3 entire homes look hotel-like in central neighbourhoods (Bourse 31%, Louvre 29%, against 19% Paris-wide), but the largest numbers are in big outer arrondissements (Popincourt 1,188; Buttes-Montmartre 1,153).
- Hotel-like listings are more often run by multi-listing hosts: about 50%, against about 30% for other active entire homes (use your corrected number).

![Share of hotel-like entire homes by neighbourhood](docs/fig_portfolio_share_hotel_like_by_neighbourhood.png)

**Method**
- Data: Inside Airbnb, Paris snapshot of 16 Sep 2026 (77,149 listings).
- Proxy: reviews in the last 12 months converted into estimated nights
  (assumed review rate and stay length), with a sensitivity analysis over both.
- Tools: Python (pandas, seaborn), DuckDB for the earlier SQL exploration.

**Limits:** reviews are a proxy for stays; the cap applies to main residences only; see the notebook.

**Notebook:** [python/10_hotel_like_market.ipynb](python/10_hotel_like_market.ipynb)

**Reproduce:** download `listings.csv.gz` from Inside Airbnb into `data/raw/`, install
`requirements.txt`, then run the notebook top to bottom.

### Power BI
Open `powerbi/hotel_like_market.pbip`, then set the `ProjectRoot` parameter (Transform data → Manage Parameters) to your local clone path and refresh.