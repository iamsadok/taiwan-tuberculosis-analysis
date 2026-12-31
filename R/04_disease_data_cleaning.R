library(readr)      # 匯入及匯出 CSV 資料
library(dplyr)      # 資料整理、篩選、分組及合併
library(ggplot2)    # 資料視覺化
library(tidyr)      # 資料格式轉換
library(readxl)
# ------------------------------------------------------------
# 1. 匯入結核病資料
# ------------------------------------------------------------
pop_all <- read_excel(
  "data/raw/taiwan_population_clean.xlsx",
  sheet = "all"
)
# 匯入經 Excel 初步清理後的結核病病例資料
tb_all <- read_csv(
  "data/processed/tb_new_cases_clean.csv",
  show_col_types = FALSE
)

# 初步檢視資料結構
head(tb_all)
glimpse(tb_all)
dim(tb_all)


# ------------------------------------------------------------
# 2. 結核病資料品質檢查
# ------------------------------------------------------------

# 2-1. 檢查各欄位是否有缺失值
colSums(is.na(tb_all))


# 2-2. 檢查縣市與年份是否有重複資料
# 預期每個縣市每年只有一筆資料
tb_all %>%
  count(縣市別, 年別) %>%
  filter(n != 1)


# 2-3. 檢查病例數是否有負值
tb_all %>%
  filter(
    發生數 < 0 |
      男性發生數 < 0 |
      女性發生數 < 0 |
      `0-44歲發生數` < 0 |
      `45-64歲發生數` < 0 |
      `65歲以上發生數` < 0
  )


# 2-4. 檢查全國病例數是否等於各縣市病例數加總
# 排除「全台灣」資料，避免重複計算
tb_city_total <- tb_all %>%
  filter(縣市別 != "全台灣") %>%
  group_by(年別) %>%
  summarise(
    縣市病例加總 = sum(發生數)
  )

# 取得原始資料中的全國病例數
tb_national <- tb_all %>%
  filter(縣市別 == "全台灣") %>%
  select(
    年別,
    全國病例數 = 發生數
  )

# 合併縣市加總與全國病例數，計算差異
tb_check <- tb_city_total %>%
  left_join(tb_national, by = "年別") %>%
  mutate(
    差異 = 縣市病例加總 - 全國病例數
  )

# 檢視核對結果
tb_check

# 篩選有差異的年份
# 預期不應有任何資料
tb_check %>%
  filter(差異 != 0)


# ------------------------------------------------------------
# 3. 人口資料整理與結核病資料整合
# ------------------------------------------------------------

# 3-1. 整理縣市年度人口資料
# 將男性與女性人口加總，取得各縣市總人口及年齡層人口

pop_city_total <- pop_all %>%
  group_by(區域別, 年份) %>%
  summarise(
    總人口 = sum(總計),
    `0-44歲人口` = sum(`0-44歲`),
    `45-64歲人口` = sum(`45-64歲`),
    `65歲以上人口` = sum(`65歲以上`),
    .groups = "drop"
  )

# 檢視整理後的人口資料
head(pop_city_total)
dim(pop_city_total)


# 3-2. 整理縣市結核病資料
# 排除全國彙總資料，只保留22個縣市
# 分析期間限制為2011–2025年，與人口資料一致

tb_city <- tb_all %>%
  filter(
    縣市別 != "全台灣",
    年別 >= 2011,
    年別 <= 2025
  )

# 檢視整理後的病例資料
head(tb_city)
dim(tb_city)


# 3-3. 合併結核病病例資料與人口資料
# 依照縣市名稱及年份進行配對

tb_analysis <- tb_city %>%
  left_join(
    pop_city_total,
    by = c("縣市別" = "區域別", "年別" = "年份")
  )

# 檢查合併後資料
head(tb_analysis)
dim(tb_analysis)
glimpse(tb_analysis)

# 檢查人口資料是否成功配對
# 預期各欄位皆沒有缺失值
colSums(is.na(tb_analysis))


# ------------------------------------------------------------
# 4. 計算縣市結核病發生率
# ------------------------------------------------------------

# 4-1. 計算縣市粗發生率
# 粗發生率 = 全體病例數 / 總人口 × 100,000

tb_analysis <- tb_analysis %>%
  mutate(
    粗發生率 = 發生數 / 總人口 * 100000
  )

# 檢視粗發生率計算結果
head(
  tb_analysis %>%
    select(
      縣市別,
      年別,
      發生數,
      總人口,
      粗發生率
    )
)


# 4-2. 計算各年齡層發生率
# 年齡別發生率 = 該年齡層病例數 / 該年齡層人口 × 100,000

tb_analysis <- tb_analysis %>%
  mutate(
    `0-44歲發生率` =
      `0-44歲發生數` / `0-44歲人口` * 100000,
    
    `45-64歲發生率` =
      `45-64歲發生數` / `45-64歲人口` * 100000,
    
    `65歲以上發生率` =
      `65歲以上發生數` / `65歲以上人口` * 100000
  )

# 檢視各年齡層發生率
head(
  tb_analysis %>%
    select(
      縣市別,
      年別,
      粗發生率,
      `0-44歲發生率`,
      `45-64歲發生率`,
      `65歲以上發生率`
    )
)


# 4-3. 檢查各年齡層人口是否大於0
# 避免計算發生率時出現除以0的問題

tb_analysis %>%
  filter(
    `0-44歲人口` <= 0 |
      `45-64歲人口` <= 0 |
      `65歲以上人口` <= 0
  )


# 4-4. 檢查年齡別發生率是否有異常值
# 檢查缺失值（NA）及無限大（Inf）

tb_analysis %>%
  filter(
    is.na(`0-44歲發生率`) |
      is.na(`45-64歲發生率`) |
      is.na(`65歲以上發生率`) |
      is.infinite(`0-44歲發生率`) |
      is.infinite(`45-64歲發生率`) |
      is.infinite(`65歲以上發生率`)
  )


# ------------------------------------------------------------
# 5. 計算全國年度病例數、人口數及發生率
# ------------------------------------------------------------

# 5-1. 依年份加總22個縣市的病例數與人口數
# 每個年份彙整為一筆全國資料

tb_national_analysis <- tb_analysis %>%
  group_by(年別) %>%
  summarise(
    總病例數 = sum(發生數),
    總人口 = sum(總人口),
    
    `0-44歲病例數` = sum(`0-44歲發生數`),
    `0-44歲人口` = sum(`0-44歲人口`),
    
    `45-64歲病例數` = sum(`45-64歲發生數`),
    `45-64歲人口` = sum(`45-64歲人口`),
    
    `65歲以上病例數` = sum(`65歲以上發生數`),
    `65歲以上人口` = sum(`65歲以上人口`),
    
    .groups = "drop"
  )

# 檢視全國年度彙總資料
head(tb_national_analysis)
dim(tb_national_analysis)


# 5-2. 計算全國粗發生率及各年齡層發生率

tb_national_analysis <- tb_national_analysis %>%
  mutate(
    粗發生率 = 總病例數 / 總人口 * 100000,
    
    `0-44歲發生率` =
      `0-44歲病例數` / `0-44歲人口` * 100000,
    
    `45-64歲發生率` =
      `45-64歲病例數` / `45-64歲人口` * 100000,
    
    `65歲以上發生率` =
      `65歲以上病例數` / `65歲以上人口` * 100000
  )

# 檢視全國年度發生率
tb_national_analysis %>%
  select(
    年別,
    總病例數,
    粗發生率,
    `0-44歲發生率`,
    `45-64歲發生率`,
    `65歲以上發生率`
  )


# 5-3. 核對全國病例數
# 比較22個縣市病例加總與原始資料中的全國病例數

tb_national_original <- tb_all %>%
  filter(
    縣市別 == "全台灣",
    年別 >= 2011,
    年別 <= 2025
  ) %>%
  select(
    年別,
    原始全國病例數 = 發生數
  )

# 合併資料並計算差異
tb_national_check <- tb_national_analysis %>%
  left_join(
    tb_national_original,
    by = "年別"
  ) %>%
  mutate(
    差異 = 總病例數 - 原始全國病例數
  )

# 檢視核對結果
tb_national_check %>%
  select(
    年別,
    總病例數,
    原始全國病例數,
    差異
  )

# 篩選有差異的年份
# 預期不應有任何資料
tb_national_check %>%
  filter(差異 != 0)


# ------------------------------------------------------------
# 6. 全國結核病粗發生率趨勢圖
# ------------------------------------------------------------

# 繪製2011–2025年全國粗發生率年度趨勢

p_tb_national <- ggplot(
  tb_national_analysis,
  aes(
    x = 年別,
    y = 粗發生率
  )
) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  labs(
    title = "2011–2025年台灣結核病粗發生率趨勢",
    x = "年份",
    y = "粗發生率（每十萬人口）"
  ) +
  theme_minimal()

# 顯示圖表
p_tb_national

# 儲存圖表
ggsave(
  "output/figures/tb_national_trend.png",
  plot = p_tb_national,
  width = 10,
  height = 6,
  dpi = 300
)


# ------------------------------------------------------------
# 7. 不同年齡層結核病發生率趨勢分析
# ------------------------------------------------------------

# 7-1. 將年齡別發生率由寬格式轉換為長格式
# 方便後續利用ggplot2繪製多組趨勢線

tb_age_trend <- tb_national_analysis %>%
  select(
    年別,
    `0-44歲發生率`,
    `45-64歲發生率`,
    `65歲以上發生率`
  ) %>%
  pivot_longer(
    cols = -年別,
    names_to = "年齡層",
    values_to = "發生率"
  )

# 檢視轉換結果
head(tb_age_trend)
dim(tb_age_trend)


# 7-2. 繪製不同年齡層發生率趨勢圖
# 使用不同顏色區分三個年齡層

p_tb_age <- ggplot(
  tb_age_trend,
  aes(
    x = 年別,
    y = 發生率,
    color = 年齡層
  )
) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  labs(
    title = "2011–2025年台灣各年齡層結核病發生率趨勢",
    x = "年份",
    y = "發生率（每十萬人口）",
    color = "年齡層"
  ) +
  theme_minimal()

# 顯示圖表
p_tb_age

# 儲存圖表
ggsave(
  "output/figures/tb_age_trend.png",
  plot = p_tb_age,
  width = 10,
  height = 6,
  dpi = 300
)


# ------------------------------------------------------------
# 8. 匯出分析資料
# ------------------------------------------------------------

# 8-1. 匯出縣市年度分析資料
readr::write_excel_csv(
  tb_analysis,
  "output/tables/tb_analysis_2011_2025.csv"
)

# 8-2. 匯出全國年度分析資料
readr::write_excel_csv(
  tb_national_analysis,
  "output/tables/tb_national_analysis_2011_2025.csv"
)

# 8-3. 匯出年齡層趨勢資料
readr::write_excel_csv(
  tb_age_trend,
  "output/tables/tb_age_trend_2011_2025.csv"
)