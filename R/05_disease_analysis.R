library(readr)
library(dplyr)
library(ggplot2)
library(tidyr)

#1.匯入整理後資料
tb_analysis<-read_csv(
  "output/tables/tb_analysis_2011_2025.csv",
  show_col_types=FALSE
)
tb_national_analysis<-read_csv(
  "output/tables/tb_national_analysis_2011_2025.csv",
  show_col_types=FALSE
)
#初步檢查
head(tb_analysis)
dim(tb_analysis)
head(tb_national_analysis)
dim(tb_national_analysis)

#2.2025各縣市結核病發生率比較
#2-1.篩選資料
city_tb_2025<-tb_analysis%>%
  filter(年別==2025)%>%
  select(
    縣市別,
    發生數,
    總人口,
    粗發生率
  )
head(city_tb_2025)
dim(city_tb_2025)

#2-2.粗發生率排序
city_tb_2025<-city_tb_2025%>%
  arrange(desc(粗發生率))
city_tb_2025

#3.繪製2025各縣市結核病粗發生率長條圖
p_city_tb_2025<-ggplot(
  city_tb_2025,
  aes(
    x=reorder(縣市別,粗發生率),
    y=粗發生率
  )
)+
  geom_col()+
  coord_flip()+
  labs(
    title="2025年台灣各縣市結核病粗發生率",
    x="縣市",
    y="粗發生率(每十萬人口)"
  )+
  theme_minimal()
p_city_tb_2025
ggsave(
  "output/figures/tb_city_2025.png",
  plot=p_city_tb_2025,
  width=10,
  height=7,
  dpi=300
)

#4.2011-2025年各縣市結核病發生率趨勢
#4-1.整理各縣市年度粗發生率
city_tb_trend<-tb_analysis%>%
  select(
    縣市別,
    年別,
    發生數,
    粗發生率
  )
head(city_tb_trend)
dim(city_tb_trend)

#4-2.繪製各縣市年度粗發生率趨勢圖
p_city_tb_trend<-ggplot(
  city_tb_trend,
  aes(
    x=年別,
    y=粗發生率
  )
)+
  geom_line(linewidth=0.7)+
  geom_point(size=1)+
  facet_wrap(
    ~縣市別,
    scales="free_y"
  )+
  labs(
    title="2011-2025年各縣市結核病粗發生率趨勢",
    x="年份",
    y="粗發生率(每十萬人口)"
  )+
  theme_minimal()
p_city_tb_trend
ggsave(
  "output/figures/tb_city_trend_2011_2025.png",
  plot = p_city_tb_trend,
  width = 12,
  height = 9,
  dpi = 300
)

#5.2011-2025年各縣市結核病發生率變化比較
#5-1.篩選資料
city_tb_change<-tb_analysis%>%
  filter(年別%in%c(2011,2025))%>%
  select(
    縣市別,
    年別,
    粗發生率
  )
city_tb_change
dim(city_tb_change)

#5-2.長格式轉換成寬格式
city_tb_change<-city_tb_change%>%
  pivot_wider(
    names_from=年別,
    values_from=粗發生率,
    names_prefix="發生率_"
  )
city_tb_change
dim(city_tb_change)

#5-3.計算各縣市發生率變化
city_tb_change<-city_tb_change%>%
  mutate(
    發生率變化=
      發生率_2025-發生率_2011,
    變化百分比=
      (發生率_2025-發生率_2011)/發生率_2011*100
  )%>%
  arrange(發生率變化)
city_tb_change
write_csv(
  city_tb_change,
  "output/tables/tb_city_rate_change_2011_2025.csv"
)

#5-4.繪製變化圖
p_city_tb_change<-ggplot(
  city_tb_change,
  aes(
    x=reorder(縣市別,發生率變化),
    y=發生率變化
  )
)+
  geom_col()+
  coord_flip()+
  geom_hline(
    yintercept=0,
    linetype="dashed"
  )+
  labs(
    title="2011-2025年各縣市結核病粗發生率變化",
    x="縣市",
    y="粗發生率變化(每十萬人口)"
  )+
  theme_minimal()
p_city_tb_change
ggsave("output/figures/tb_city_rate_change_2011_2025.png",
       plot=p_city_tb_change,
       width=10,
       height=7,
       dpi=300
)   

#6.各縣市年齡別結核病發生率比較
#6-1.篩選2025年各縣市資料
city_tb_age_2025<-tb_analysis%>%
  filter(年別==2025)%>%
  select(
    縣市別,
    `0-44歲發生數`,
    `45-64歲發生數`,
    `65歲以上發生數`,
    `0-44歲發生率`,
    `45-64歲發生率`,
    `65歲以上發生率`
  )
city_tb_age_2025
dim(city_tb_age_2025)

#6-2.寬格式轉為長格式
city_tb_age_long<-city_tb_age_2025%>%
  select(
    縣市別,
    `0-44歲發生率`,
    `45-64歲發生率`,
    `65歲以上發生率`
  )%>%
  pivot_longer(
    cols=-縣市別,
    names_to="年齡層",
    values_to="發生率"
  )
city_tb_age_long
dim(city_tb_age_long)

#6-3.繪製比較圖
p_city_tb_age<-ggplot(
  city_tb_age_long,
  aes(
    x=縣市別,
    y=發生率,
    fill=年齡層
  )
)+
  geom_col(
    position="dodge"
  )+
  labs(
    title="2025年各縣市不同年齡層結核病發生率",
    x="縣市",
    y="發生率(每十萬人口)",
    fill="年齡層"
  )+
  theme_minimal()+
  theme(
    axis.text.x=element_text(
      angle=45,
      hjust=1
    )
  )
p_city_tb_age
ggsave(
  "output/figures/tb_city_age_2025.png",
  plot = p_city_tb_age,
  width = 12,
  height = 7,
  dpi = 300
)

#各年齡層發生率前三名

city_tb_age_top3 <- city_tb_age_long %>%
  group_by(年齡層) %>%
  slice_max(
    order_by = 發生率,
    n = 3,
    with_ties = FALSE
  ) %>%
  arrange(年齡層, desc(發生率))

city_tb_age_top3

#儲存結果
# 儲存各縣市年齡別發生率
write_csv(
  city_tb_age_long,
  "output/tables/tb_city_age_2025.csv"
)

# 儲存各年齡層前三名
write_csv(
  city_tb_age_top3,
  "output/tables/tb_city_age_top3_2025.csv"
)

#7.直接年齡標準化發生率分析
#7-1.計算2025年全國各年齡層標準人口
standard_pop<-tb_analysis%>%
  filter(年別==2025)%>%
  summarise(
    `0-44歲人口` = sum(`0-44歲人口`),
    `45-64歲人口` = sum(`45-64歲人口`),
    `65歲以上人口` = sum(`65歲以上人口`)
  )
standard_pop

#7-2.計算各年齡層標準人口權重
standard_weight<-standard_pop%>%
  pivot_longer(
    cols=everything(),
    names_to="年齡層",
    values_to="標準人口"
  )%>%
  mutate(
    年齡層 = recode(
      年齡層,
      `0-44歲人口` = "0-44歲發生率",
      `45-64歲人口` = "45-64歲發生率",
      `65歲以上人口` = "65歲以上發生率"
    ),
    標準權重 = 標準人口 / sum(標準人口)
  )
standard_weight

#7-3.計算各縣市年齡標準化發生率
city_tb_asr<-city_tb_age_long%>%
  left_join(
    standard_weight%>%
      select(年齡層,標準權重),
    by="年齡層"
  )%>%
  mutate(
    加權發生率=發生率*標準權重
  )%>%
  group_by(縣市別)%>%
  summarise(
    年齡標準化發生率=sum(加權發生率),
    .groups="drop"
  )
city_tb_asr

#合併粗發生率與年齡標準化發生率
city_tb_rate_compare <- tb_analysis %>%
  filter(年別 == 2025) %>%
  select(縣市別, 粗發生率) %>%
  left_join(
    city_tb_asr,
    by = "縣市別"
  ) %>%
  mutate(
    粗發生率排名 = min_rank(desc(粗發生率)),
    標準化發生率排名 = min_rank(desc(年齡標準化發生率)),
    排名變化 = 粗發生率排名 - 標準化發生率排名
  ) %>%
  arrange(desc(粗發生率))
city_tb_rate_compare

#8.繪製粗發生率與標準化發生率比較圖
p_rate_compare <- ggplot(
  city_tb_rate_compare,
  aes(
    x = 粗發生率,
    y = 年齡標準化發生率,
    label = 縣市別
  )
) +
  geom_point(size = 3) +
  geom_text(
    nudge_y = 1.5,
    size = 3
  ) +
  geom_abline(
    slope = 1,
    intercept = 0,
    linetype = "dashed"
  ) +
  labs(
    title = "2025年各縣市結核病粗發生率與年齡標準化發生率比較",
    x = "粗發生率（每十萬人口）",
    y = "年齡標準化發生率（每十萬人口）"
  ) +
  theme_minimal()

p_rate_compare
ggsave(
  "output/figures/tb_city_crude_asr_compare_2025.png",
  plot = p_rate_compare,
  width = 10,
  height = 8,
  dpi = 300
)