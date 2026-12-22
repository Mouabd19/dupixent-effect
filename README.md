# The Dupixent Effect

**Forecasting Sanofi's drug sales to 2027 with PostgreSQL and Python**

[English](#question) | [Version française](#version-française)

![Actual sales and 2027 scenarios](figures/01_scenarios_2027.png)

## Question

Where will Sanofi's main drugs stand in 2027, and which products drive the change?

The project covers 15 products, which made 65% of Sanofi's 2025 sales. The forecast uses data up to the end of 2025.

Data: yearly sales in € million, from Sanofi's annual results press releases: [2020](https://www.sec.gov/Archives/edgar/data/1121404/000112140421000002/pressreleaseq42020english.htm), [2021](https://www.sec.gov/Archives/edgar/data/1121404/000112140422000002/pressreleaseq42021english.htm), [2022](https://www.sanofi.com/en/media-room/press-releases/2023/2023-02-03-06-30-00-2601072), [2023](https://www.sec.gov/Archives/edgar/data/1121404/000112140424000003/pressreleaseq42023english.htm), [2024](https://www.sanofi.com/assets/dotcom/pressreleases/2025/2025-01-30-06-30-00-3017713-en.pdf), [2025](https://www.sec.gov/Archives/edgar/data/1121404/000112140426000001/pressreleaseq42025english.htm).

## Key results

1. **Sales of the 15 products could reach about €37.1bn in 2027**, up from €28.3bn in 2025. The low and high scenarios give €33.9bn and €40.4bn.
2. **Dupixent brings about 80% of that increase** and would make 61% of the 2027 total. The forecast depends mostly on one drug.
3. **A simple rule beats a regression.** On 38 past one-year forecasts, repeating the last growth rate, capped at 30%, gives a mean error of 12.7%. A 3-year regression trend gives 24.5%, and assuming no growth gives 21.5%.

![Growth by life-cycle stage](figures/02_growth_by_stage.png)

## Method

1. **Load** four CSV files into PostgreSQL.
2. **Measure growth** for each product: year over year, and on average since 2020 (or since launch for newer products).
3. **Classify** each product by life-cycle stage (launch, growth, mature, decline), using a log-linear trend over 2023-2025.
4. **Forecast** each product with its last growth rate, capped at 30%. The low and high scenarios remove or add 5 points of growth per year.
5. **Backtest** the rule on 2023, 2024 and 2025, using only the data available before each year.

![Backtest](figures/03_backtest.png)

## Reality check: Dupixent in 2026

Sanofi has since published its results for the first nine months of 2026. The model did not use them.

| Dupixent | € million |
|---|---|
| Actual, January to September 2026 | 15,011 |
| Full year 2026, if Q4 equals Q3 (5,687) | about 20,700 |
| Model, central scenario | 18,890 |
| Model, high scenario | 19,675 |

The model is probably too low, even in its high scenario. In euros, Dupixent's growth slowed from 29% in 2023 to 20% in 2025, then reached about 31% in the first nine months of 2026. A rule based only on past growth cannot see such a turn.

Source: [Sanofi Q3 2026 press release](https://www.sanofi.com/en/media-room/press-releases/2026/2026-10-30-06-30-00-3392028)

## Limits

- **Few data points:** three to six yearly values per product. Quarterly data would be the first improvement.
- **No patents, competitors or new approvals:** the model could not foresee the fall of Aubagio in 2023 (-53%).
- **Chosen thresholds:** the 30% cap, the 5-point scenarios and the life-cycle limits are assumptions, set after seeing the data. The backtest error is therefore probably a little optimistic.
- **Exchange rates included:** sales are in reported euros. At constant exchange rates, Dupixent grew by 34.0%, 23.1% and 25.2% in 2023, 2024 and 2025, so part of the slowdown comes from currencies.
- **Two-year error not measured:** the backtest looks one year ahead, while the forecast goes to 2027.
- **ALTUVIIIO and Beyfortus are not backtested:** they were launched in 2023 and have too little history.

## Project structure

```
data/        source CSV files
sql/         00 to 08, one file per step, from loading to product shares
notebooks/   runs the SQL files and draws the figures
figures/     exported charts
```

SQL used: joins, CTEs, window functions (`LAG`, `ROW_NUMBER`), `FILTER`, regression aggregates (`REGR_SLOPE`, `REGR_R2`), `CROSS JOIN` and `generate_series`.

## Run it

You need PostgreSQL and Python 3. Run these commands from the project root:

```bash
createdb sanofi
psql -d sanofi -f sql/00_create_tables.sql

python3 -m venv sanofi
source sanofi/bin/activate
pip install -r requirements.txt
jupyter nbconvert --to notebook --execute --inplace notebooks/sanofi_forecast.ipynb
```

---

## Version française

**Prévoir les ventes de médicaments de Sanofi jusqu'en 2027, avec PostgreSQL et Python**

### Question

Où en seront les principaux médicaments de Sanofi en 2027, et quels produits expliquent l'évolution ?

Le projet porte sur 15 produits, soit 65 % des ventes de Sanofi en 2025. La prévision utilise les données jusqu'à fin 2025.

Données : ventes annuelles en M€, tirées des communiqués de résultats annuels de Sanofi : [2020](https://www.sec.gov/Archives/edgar/data/1121404/000112140421000002/pressreleaseq42020english.htm), [2021](https://www.sec.gov/Archives/edgar/data/1121404/000112140422000002/pressreleaseq42021english.htm), [2022](https://www.sanofi.com/en/media-room/press-releases/2023/2023-02-03-06-30-00-2601072), [2023](https://www.sec.gov/Archives/edgar/data/1121404/000112140424000003/pressreleaseq42023english.htm), [2024](https://www.sanofi.com/assets/dotcom/pressreleases/2025/2025-01-30-06-30-00-3017713-en.pdf), [2025](https://www.sec.gov/Archives/edgar/data/1121404/000112140426000001/pressreleaseq42025english.htm).

### Résultats

1. **Les ventes des 15 produits pourraient atteindre environ 37,1 Md€ en 2027**, contre 28,3 Md€ en 2025. Les scénarios bas et haut donnent 33,9 et 40,4 Md€.
2. **Dupixent apporte environ 80 % de cette hausse** et pèserait 61 % du total en 2027. La prévision dépend surtout d'un seul médicament.
3. **Une règle simple bat la régression.** Sur 38 prévisions passées à un an, reprendre la dernière croissance, plafonnée à 30 %, donne une erreur moyenne de 12,7 %. La tendance par régression sur 3 ans donne 24,5 %, et l'hypothèse sans croissance 21,5 %.

### Méthode

1. **Charger** quatre fichiers CSV dans PostgreSQL.
2. **Mesurer la croissance** de chaque produit : d'une année sur l'autre, et en moyenne depuis 2020 (ou depuis le lancement pour les plus récents).
3. **Classer** chaque produit selon son stade de vie (lancement, croissance, maturité, déclin), avec une tendance log-linéaire sur 2023-2025.
4. **Prévoir** chaque produit avec sa dernière croissance, plafonnée à 30 %. Les scénarios bas et haut retirent ou ajoutent 5 points de croissance par an.
5. **Tester la règle sur le passé** (2023, 2024 et 2025), avec les seules données connues avant chaque année.

### Confrontation au réel : Dupixent en 2026

Sanofi a publié depuis ses résultats des neuf premiers mois de 2026, que le modèle n'a pas utilisés. Dupixent atteint déjà 15 011 M€. Si le quatrième trimestre égale le troisième, l'année finirait vers 20 700 M€, contre 18 890 M€ prévus dans le scénario central et 19 675 M€ dans le scénario haut.

Le modèle est donc sans doute trop bas. En euros, la croissance de Dupixent a ralenti de 29 % en 2023 à 20 % en 2025, puis a atteint environ 31 % sur les neuf premiers mois de 2026 : une règle fondée sur la seule croissance passée ne peut pas voir ce retournement.

### Limites

- **Peu de données :** trois à six valeurs annuelles par produit. Des données trimestrielles seraient la première amélioration.
- **Ni brevets, ni concurrents, ni nouvelles autorisations :** le modèle ne pouvait pas prévoir la chute d'Aubagio en 2023 (-53 %).
- **Seuils choisis :** le plafond de 30 %, les écarts de 5 points et les limites des stades de vie sont des hypothèses, fixées après avoir vu les données. L'erreur mesurée est donc sans doute un peu optimiste.
- **Effet des taux de change :** les ventes sont en euros publiés. À taux de change constants, Dupixent a progressé de 34,0 %, 23,1 % et 25,2 % en 2023, 2024 et 2025 : une partie du ralentissement vient donc des devises.
- **Erreur à deux ans non mesurée :** le test porte sur un an, alors que la prévision va jusqu'en 2027.
- **ALTUVIIIO et Beyfortus ne sont pas testés :** lancés en 2023, ils ont trop peu d'historique.
