#1.建立人口老化與結核病分析資料
tb_aging_analysis<-tb_analysis%>%
  left_join(
    city_age_trend%>%
      select(
        區域別,
        年份,
        老年人口比例
      ),
    by=c(
      "縣市別"="區域別",
      "年別"="年份"
    )
  )%>%
  select(
    縣市別,
    年別,
    老年人口比例,
    粗發生率
  )
tb_aging_analysis
dim(tb_aging_analysis)
colSums(is.na(tb_aging_analysis))

#1.1主要變項描述性統計
aging_descriptive <- tb_aging_analysis %>%
  summarise(
    老年人口比例平均 = mean(老年人口比例),
    老年人口比例標準差 = sd(老年人口比例),
    老年人口比例最小值 = min(老年人口比例),
    老年人口比例最大值 = max(老年人口比例),
    
    粗發生率平均 = mean(粗發生率),
    粗發生率標準差 = sd(粗發生率),
    粗發生率最小值 = min(粗發生率),
    粗發生率最大值 = max(粗發生率)
  )

aging_descriptive

#2.繪製人口老化與結核病發生率散佈圖
p_aging_tb<-ggplot(
  tb_aging_analysis,
  aes(
    x=老年人口比例,
    y=粗發生率
  )
)+
  geom_point(
    alpha=0.6,
    size=2
  )+
  geom_smooth(
    method="lm",
    se=TRUE
  )+
  labs(
    title = "人口老化與結核病發生率的關係",
    subtitle = "台灣22縣市，2011–2025年",
    x = "老年人口比例（%）",
    y = "結核病粗發生率（每十萬人口）"
  )+
  theme_minimal()
p_aging_tb

ggsave(
  "output/figures/tb_aging_scatter_2011_2025.png",
  plot = p_aging_tb,
  width = 10,
  height = 7,
  dpi = 300
)

#3.Pearson相關分析
pearson_result<-cor.test(
  tb_aging_analysis$老年人口比例,
  tb_aging_analysis$粗發生率,
  method="pearson"
)
pearson_result

#4.Spearman等級相關分析
spearman_result <- cor.test(
  tb_aging_analysis$老年人口比例,
  tb_aging_analysis$粗發生率,
  method = "spearman",
  exact = FALSE
)
spearman_result

#5.各年度縣市間的 Pearson 相關分析
yearly_correlation <- tb_aging_analysis %>%
  group_by(年別) %>%
  summarise(
    Pearson_r = cor(
      老年人口比例,
      粗發生率,
      method = "pearson"
    ),
    .groups = "drop"
  )
yearly_correlation

#6.繪製年度相關係數趨勢圖
p_yearly_correlation <- ggplot(
  yearly_correlation,
  aes(
    x = 年別,
    y = Pearson_r
  )
) +
  geom_line() +
  geom_point(size = 3) +
  geom_hline(
    yintercept = 0,
    linetype = "dashed"
  ) +
  labs(
    title = "2011–2025年各縣市人口老化與結核病發生率相關係數",
    x = "年度",
    y = "Pearson相關係數"
  ) +
  scale_x_continuous(
    breaks = seq(2011, 2025, by = 2)
  ) +
  theme_minimal()
p_yearly_correlation
ggsave(
  "output/figures/tb_yearly_correlation.png",
  plot = p_yearly_correlation,
  width = 10,
  height = 6,
  dpi = 300
)

#7.簡單線性回歸
aging_lm<-lm(
  粗發生率~老年人口比例,
  data=tb_aging_analysis
)
summary(aging_lm)
aging_lm_result <- broom::tidy(aging_lm)

write.csv(
  aging_lm_result,
  "output/tables/tb_aging_linear_regression.csv",
  row.names = FALSE
)