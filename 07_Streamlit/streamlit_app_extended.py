"""
Reference Streamlit dashboard — extends app_first.py (BMI calculator) with the
standard Streamlit features the course links cover: inputs, layout, dataframes,
charts, caching, and session state.

Run with:
    pip install streamlit pandas numpy
    streamlit run app_extended.py
"""
import io
import numpy as np
import pandas as pd
import streamlit as st


st.set_page_config(page_title="Streamlit reference", page_icon=":bar_chart:", layout="wide")
st.title("Streamlit reference dashboard")
st.caption("Extends the BMI calculator from `app_first.py` with the full feature set.")


# ---------- Sidebar navigation ----------
page = st.sidebar.radio(
    "Demo",
    ["BMI calculator", "Sales explorer", "Live chart + session state"],
)
st.sidebar.markdown("---")
st.sidebar.write("Streamlit:", st.__version__)


# ============================================================
# Page 1 — BMI calculator (same logic as app_first.py, tidied)
# ============================================================
def page_bmi():
    st.header("BMI calculator")

    col1, col2 = st.columns(2)
    weight = col1.number_input("Weight (kg)", min_value=0.0, value=70.0, format="%.2f")
    height_unit = col2.radio("Height unit", ["Centimeters", "Meters", "Feet"], horizontal=True)
    height = st.number_input(f"Height ({height_unit.lower()})", min_value=0.0,
                             value=170.0 if height_unit == "Centimeters" else 1.7,
                             format="%.2f")

    if st.button("Calculate BMI", type="primary"):
        height_m = {"Centimeters": height / 100,
                    "Meters":      height,
                    "Feet":        height / 3.281}[height_unit]
        if height_m <= 0:
            st.error("Height must be greater than zero.")
            return
        bmi = weight / (height_m ** 2)
        st.metric("BMI", f"{bmi:.2f}")
        if   bmi < 16:   st.error("Extremely underweight")
        elif bmi < 18.5: st.warning("Underweight")
        elif bmi < 25:   st.success("Healthy")
        elif bmi < 30:   st.warning("Overweight")
        else:            st.error("Extremely overweight")


# ============================================================
# Page 2 — Sales explorer (DataFrame, filter, chart, download)
# ============================================================
@st.cache_data
def load_sales():
    rng = np.random.default_rng(7)
    rows = 500
    return pd.DataFrame({
        "Region":  rng.choice(["East", "West", "North", "South"], rows),
        "Product": rng.choice(["Pen", "Pencil", "Book", "Bag"],    rows),
        "Month":   rng.choice(["Jan", "Feb", "Mar", "Apr", "May", "Jun"], rows),
        "Sales":   rng.integers(80, 500, rows),
        "Profit":  rng.integers(10, 200, rows),
    })


def page_sales():
    st.header("Sales explorer")
    df = load_sales()

    f1, f2 = st.columns(2)
    regions  = f1.multiselect("Region",  df["Region"].unique(),  default=list(df["Region"].unique()))
    products = f2.multiselect("Product", df["Product"].unique(), default=list(df["Product"].unique()))
    df_f = df[df["Region"].isin(regions) & df["Product"].isin(products)]

    k1, k2, k3 = st.columns(3)
    k1.metric("Rows",         len(df_f))
    k2.metric("Total Sales",  f"{df_f['Sales'].sum():,}")
    k3.metric("Avg Profit",   f"{df_f['Profit'].mean():.1f}")

    tab1, tab2, tab3 = st.tabs(["Data", "Bar chart", "Pivot"])
    with tab1:
        st.dataframe(df_f, use_container_width=True, hide_index=True)
        buf = io.StringIO()
        df_f.to_csv(buf, index=False)
        st.download_button("Download filtered CSV", buf.getvalue(),
                           file_name="sales_filtered.csv", mime="text/csv")
    with tab2:
        chart_df = df_f.groupby("Month")["Sales"].sum().reindex(
            ["Jan", "Feb", "Mar", "Apr", "May", "Jun"]).fillna(0)
        st.bar_chart(chart_df)
    with tab3:
        pivot = df_f.pivot_table(values="Sales", index="Region", columns="Product",
                                 aggfunc="sum", fill_value=0)
        st.dataframe(pivot, use_container_width=True)


# ============================================================
# Page 3 — Live chart + session state
# ============================================================
def page_live():
    st.header("Live random walk")
    if "series" not in st.session_state:
        st.session_state.series = [100.0]

    col1, col2 = st.columns(2)
    if col1.button("Add tick"):
        last = st.session_state.series[-1]
        st.session_state.series.append(last + np.random.normal(0, 1))
    if col2.button("Reset"):
        st.session_state.series = [100.0]

    df = pd.DataFrame({"value": st.session_state.series})
    st.line_chart(df, height=300)
    st.write(f"Ticks: {len(df)}, last value: {df['value'].iloc[-1]:.2f}")


# ============================================================
# Route
# ============================================================
{
    "BMI calculator":              page_bmi,
    "Sales explorer":              page_sales,
    "Live chart + session state":  page_live,
}[page]()
