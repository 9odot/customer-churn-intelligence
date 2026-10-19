# Customer Churn Intelligence

An end-to-end project that predicts which customers are likely to churn, explains why, and recommends actions to retain them.

## Project Structure

| Folder | Purpose |
|---|---|
| `data/` | `raw/` original data (not tracked), `processed/` cleaned data (not tracked) |
| `sql/` | Schema, analysis queries, and views |
| `notebooks/` | Cleaning, EDA, and model experiments |
| `src/` | Reusable pipeline, feature, training, evaluation, explanation, recommendation, and optimization code |
| `dashboard/` | Streamlit dashboard (`app.py`) |
| `tests/` | Unit tests |
| `reports/` | Generated figures and outputs |
| `models/` | Saved models (not tracked) |
| `docs/` | Project documentation, see [docs/README.md](docs/README.md) |

## Getting Started

```bash
git clone https://github.com/9odot/customer-churn-intelligence.git
cd customer-churn-intelligence
python -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate
pip install -r requirements.txt
```

Place the raw dataset in `data/raw/` (it is git-ignored), then run the notebooks in order:

1. `01_data_cleaning.ipynb`
2. `02_eda.ipynb`
3. `03_model_experiments.ipynb`

Run the dashboard:

```bash
streamlit run dashboard/app.py
```

## Documentation

All project documents live in [`docs/`](docs/README.md).

## Team

- 9odot
