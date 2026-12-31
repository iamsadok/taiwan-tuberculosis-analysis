# Taiwan Tuberculosis Analysis
# 臺灣人口老化與結核病發生率分析（2011–2025）

## 1. 專案簡介（Project Overview）

本專案使用臺灣政府公開資料，分析2011年至2025年間人口老化與結核病發生情形，探討全國及各縣市結核病發生趨勢、年齡差異，以及人口老化與結核病發生率之間的關聯。

本研究以縣市年度資料為分析單位，透過 R 進行資料整理、統計分析、迴歸建模與視覺化。

## 2. 研究目的（Research Objectives）

1. 分析2011年至2025年臺灣結核病發生趨勢。
2. 比較各縣市結核病發生率及地區差異。
3. 分析不同年齡層的結核病發生情形。
4. 探討人口老化與結核病發生率之間的關聯。

## 3. 資料來源（Data Sources）

- **人口統計資料：**內政部戶政司全球資訊網。
- **結核病資料：**政府資料開放平台，衛生福利部疾病管制署提供之「結核病－新案發生數統計（縣市別、性別、年齡別）」。

研究期間：2011–2025年。

## 4. 分析方法（Methods）

使用 R 進行以下分析：

- 資料清理與整併（Data Cleaning and Integration）
- 描述性統計（Descriptive Statistics）
- 趨勢分析（Trend Analysis）
- Pearson 與 Spearman 相關分析
- 簡單線性迴歸（Linear Regression）
- Poisson 迴歸（Poisson Regression）
- 負二項迴歸（Negative Binomial Regression）
- 年度及縣市固定效果模型（Fixed Effects Model）
- 直接年齡標準化（Direct Age Standardization）
- 模型評估與殘差診斷（Model Diagnostics）

## 5. 主要研究發現（Key Findings）

1. 2011年至2025年，全國結核病新案數由12,634例下降至5,728例。
2. 65歲以上族群的結核病發生率始終高於其他年齡層。
3. 各縣市結核病發生率存在地區差異。
4. 逐年相關分析顯示，老年人口比例與結核病粗發生率皆呈正相關。
5. 在控制年度及縣市固定效果後，老年人口比例與結核病發生率的關聯未達統計顯著。

## 6. 使用工具（Tools）

- R
- RStudio
- tidyverse
- ggplot2
- MASS
- readxl

## 7. 專案結構（Project Structure）

```text
taiwan-tuberculosis-analysis/
│
├── data/
│   ├── raw/                              # 原始資料
│   │   ├── taiwan_population.xlsx
│   │   ├── taiwan_population_clean.xlsx
│   │   └── tb_new_cases.csv
│   │
│   └── processed/                        # 清理後資料
│       └── tb_new_cases_clean.csv
│
├── R/                                    # R 資料分析程式
│   ├── 01_population_import.R             # 人口資料匯入
│   ├── 02_population_cleaning.R            # 人口資料清理
│   ├── 03_population_descriptive.R         # 人口描述性統計
│   ├── 04_disease_data_cleaning.R          # 結核病資料清理
│   ├── 05_disease_analysis.R               # 結核病發生趨勢與地區分析
│   ├── 06_association_analysis.R           # 人口老化與結核病關聯分析
│   ├── 07_statistical_modeling.R           # Poisson 與負二項迴歸建模
│   └── 08_results_report.R                 # 分析結果整理與報告輸出
│
├── output/
│   ├── figures/                           # 統計圖表
│   │   ├── city_aging_change.png
│   │   ├── city_aging_trend.png
│   │   ├── national_aging_trend.png
│   │   ├── negative_binomial_fe_diagnostics.png
│   │   ├── p_city_age_2025.png
│   │   ├── tb_age_trend.png
│   │   ├── tb_aging_scatter_2011_2025.png
│   │   ├── tb_city_2025.png
│   │   ├── tb_city_age_2025.png
│   │   ├── tb_city_crude_asr_compare_2025.png
│   │   ├── tb_city_rate_change_2011_2025.png
│   │   ├── tb_city_trend_2011_2025.png
│   │   ├── tb_national_trend.png
│   │   └── tb_yearly_correlation.png
│   │
│   ├── tables/                             # 統計分析結果表格
│   │   ├── city_age_2025.csv
│   │   ├── city_age_change.csv
│   │   ├── city_age_trend.csv
│   │   ├── national_age.csv
│   │   ├── negative_binomial_fe_irr.csv
│   │   ├── negative_binomial_irr.csv
│   │   ├── negative_binomial_year_irr.csv
│   │   ├── poisson_irr.csv
│   │   ├── tb_age_trend_2011_2025.csv
│   │   ├── tb_analysis_2011_2025.csv
│   │   ├── tb_city_age_2025.csv
│   │   ├── tb_city_age_top3_2025.csv
│   │   ├── tb_city_rate_change_2011_2025.csv
│   │   └── tb_national_analysis_2011_2025.csv
│   │
│   └── report/                             # 研究報告
│       ├── methods.md
│       ├── results.md
│       └── discussion.md
│
└── README.md                               # 專案說明文件
```

## 8. 研究限制（Limitations）

本研究採用縣市年度彙整資料進行生態學分析，無法直接推論個人層級的疾病風險或因果關係。此外，尚未納入醫療資源及社經條件等其他可能影響結核病發生的因素。

## 9. 研究目的與學習成果

透過本專案實際操作公共衛生資料，練習資料清理、流行病學指標計算、統計分析、迴歸建模及研究結果解讀，建立公共衛生資料分析與 R 統計應用能力。