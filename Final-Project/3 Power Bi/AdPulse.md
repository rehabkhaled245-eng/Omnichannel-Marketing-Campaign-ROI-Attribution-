# 📊 AdPulse — Ad Campaign Performance & Attribution Dashboard

**AdPulse** is an end-to-end Marketing & Advertising Analytics Power BI dashboard developed as a graduation project for the **Digital Egypt Pioneers Initiative (DEPI) — Professional Data Analyst Track**. 

The solution provides executives and marketing operations teams with complete visibility into **$15.03M** in ad spend across **90 campaigns**, **9 marketing channels**, and **4 MENA markets** (Egypt, KSA, UAE, and Jordan), bridging the gap between high-level ROI tracking and daily budget control.

---

## 🎯 Business Problem & Data Story

1. **Context:** **$15.03M** was spent across **90 advertising campaigns** and **9 channels** over 2025, generating **12K orders** and **$15M** in direct order revenue.
2. **Conflict:** **72 out of 90 campaigns** exceeded their planned budget (531% budget utilization / $12M budget gap), while Return on Ad Spend (**ROAS**) varied drastically across channels and platforms.
3. **Resolution:** Built an interactive, multi-page Power BI report to unify budget tracking, channel efficiency (CPA & ROAS), time-series forecasting, and multi-touch customer attribution in one place.
4. **Call to Action:** Standardize ROAS tracking, cap overspending campaigns, pause low-performing display ads, and reallocate budget toward high-efficiency channels.

---

## 🚀 Key Highlights & KPIs (2025 Overview)

| Metric | Value | Insight |
| :--- | :---: | :--- |
| **Total Spend** | **$15.03M** | Significant overspend vs. $3M planned budget |
| **Order Revenue** | **$15M** | Driven by 12K total orders (~$1.3K avg order value) |
| **Platform ROAS** | **49** | Peaked in January (222) before stabilizing |
| **Paid CPA / Order CPA** | **50 / ~1K** | Lowest Paid CPA on Paid Search (14); highest on Display (419) |
| **Over-Budget Campaigns** | **72 / 90** | 80% of campaigns exceeded initial budget allocations |
| **Customer Journey** | **14 Days / 3 Touchpoints** | 42K total touchpoints across 10K customers |

---

## 📑 Dashboard Pages & Features

### 01. 🏠 Home Hub
* Centralized executive landing page displaying core KPIs, report period (`05 Jan 2025 – 31 Dec 2025`), quick navigation cards to all 7 analytical views, and a preview of the 6 strategic recommendations.

### 02. 📈 Executive Overview
* **Focus:** High-level alignment between spend, revenue, and value share.
* **Key Insights:** Reveals efficiency gaps—**Email** (24.7% value share vs. 0.2% spend), **Direct** (24.1%), and **Google Ads** (22.7%) outperform high-spend channels. Web converts **8.9K orders** vs. **3.1K** on Mobile App.

### 03. 📡 Channels Performance
* **Focus:** Granular comparison across 9 channels and paid platforms (*Google, Meta, TikTok*).
* **Key Insights:** **Google Ads** leads Paid ROAS (**68**) and **Paid Search** delivers the lowest CPA (**14**), whereas **Paid Display** shows high acquisition cost (**419 CPA**) and low return (**2 ROAS**).

### 04. 🔗 Customer Journey & Attribution
* **Focus:** Multi-touch attribution (*First Touch vs. Last Touch*) and customer conversion paths.
* **Key Insights:** Maps **42K touchpoints** across clicks, site visits, impressions, and email opens. **Google Ads** and **Facebook Ads** dominate both customer acquisition (first touch) and conversion closing (last touch).

### 05. 💰 Campaigns & Budget *(Operational View)*
* **Focus:** Daily budget monitoring and campaign-level spend discipline.
* **Key Insights:** Flags the **72 over-budget campaigns**, highlights a **$12M budget gap** across Egypt, KSA, UAE, and Jordan, and ranks top campaigns by ROAS (led by `Google_Awareness_05` at 66).

### 06. ⏳ Trend & Time Analysis
* **Focus:** Daily/monthly performance trends and a **2-month predictive forecast** (Jan–Mar 2026).
* **Key Insights:** Tracks **$743M** in total conversion value, identifies mid-year CPA inflation, and includes a *Day of Month (1–31)* range slicer.

### 07. 👥 Customer Analysis
* **Focus:** Demographic and device segmentation across **10K customers**.
* **Key Insights:** Demonstrates balanced revenue distribution across **KSA ($3.9M)**, **Egypt ($3.9M)**, **Jordan ($3.8M)**, and **UAE ($3.8M)**, with acquisition peaks in June, August, and October.

### 08. 💡 Recommendations & Action Plan
Translates analytical findings into **6 prioritized actions** linked directly to target KPIs:
* **R1 (High Priority):** Keep spend on plan — cap overspending on the 72 over-budget campaigns.
* **R2 (High Priority):** Fix or pause laggards — pause low-ROAS campaigns (e.g., `Display_Traffic`).
* **R3 (High Priority):** Rebalance channel budget — shift spend toward *Google Ads* and *Email*.
* **R4 (Medium Priority):** Scale the winners — gradually increase budgets for top ROAS campaigns (`Email_Conversion_03`).
* **R5 (Medium Priority):** Time the spend — front-load budgets ahead of peak ROAS months (January).
* **R6 (Medium Priority):** Shorten the customer journey — optimize key touchpoints driving conversions.

### ✨ Interactive UX Features
* **Custom Hover Tooltip:** Displays instant Spend, CPA, CTR, CPC, Conversion Rate, and a monthly ROAS vs. overall average (`49.42`) bar/line chart on hover.
* **Global & Page Slicers:** Filter dynamically by *Month, Day of Month, Campaign Status, Channel Type, Country,* and *Device*.

---

## 🛠️ Tech Stack & Tools

* **BI & Visualization:** Microsoft Power BI (DAX, Power Query, Custom Tooltips, Forecasting, Bookmarks & Page Navigation)
* **Data Modeling:** Star Schema connecting Campaign, Channel, Customer, Order, and Touchpoint tables
* **Presentation & Storytelling:** Executive & Operational Deck (`AdPulse Presentation`)

---

## 📂 Repository Structure

```text
├── Dashboard/
│   └── AdPulse_Dashboard.pbix        # Main Power BI report file
├── Screenshots/
│   ├── 01_Home.png
│   ├── 02_Executive_Overview.png
│   ├── 03_Channels_Performance.png
│   ├── 04_Customer_Journey.png
│   ├── 05_Campaigns_Budget.png
│   ├── 06_Trend_Time_Analysis.png
│   ├── 07_Customer_Analysis.png
│   ├── 08_Recommendations.png
│   └── 09_Tooltip.png
├── Presentation/
│   └── AdPulse_Presentation.pdf      # Project presentation deck
└── README.md
```

---

## 📸 Preview

> *Tip: Upload your dashboard screenshots to a `Screenshots/` folder in your repository and link them here using `![Executive Overview](Screenshots/02_Executive_Overview.png)`.*

---

## 🎓 Acknowledgments

Developed as part of the **DEPI (Digital Egypt Pioneers Initiative)** — *Professional Data Analyst Track*.