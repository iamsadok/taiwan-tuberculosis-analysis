#1.建立分析資料
tb_model_data<-tb_analysis%>%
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
    發生數,
    總人口,
    老年人口比例
  )
head(tb_model_data)

dim(tb_model_data)

colSums(is.na(tb_model_data))

#2.Poisson迴歸
aging_poisson<-glm(
  發生數~老年人口比例+
    offset(log(總人口)),
  family=poisson(link="log"),
  data=tb_model_data
)
summary(aging_poisson)

#3.計算IRR與95% CI
aging_irr<-exp(
  cbind(
    IRR=coef(aging_poisson),
    confint.default(aging_poisson)
  )
)
aging_irr
write.csv(
  aging_irr,
  "output/tables/poisson_irr.csv"
)
#4.Poisson模型過度離散檢查
dispersion_ratio <- deviance(aging_poisson) /
  df.residual(aging_poisson)

dispersion_ratio

#5.負二項迴歸
aging_nb <- MASS::glm.nb(
  發生數 ~ 老年人口比例 +
    offset(log(總人口)),
  data = tb_model_data
)

summary(aging_nb)

#6.負二項迴歸IRR與95% CI
aging_nb_irr <- exp(
  cbind(
    IRR = coef(aging_nb),
    confint(aging_nb)
  )
)

aging_nb_irr
write.csv(
  aging_nb_irr,
  "output/tables/negative_binomial_irr.csv"
)
#7.負二項迴歸加入年度變項
aging_nb_year <- MASS::glm.nb(
  發生數 ~ 老年人口比例 +
    factor(年別) +
    offset(log(總人口)),
  data = tb_model_data
)

summary(aging_nb_year)

#計算加入年度後的 IRR
aging_nb_year_irr <- exp(
  cbind(
    IRR = coef(aging_nb_year),
    confint.default(aging_nb_year)
  )
)
aging_nb_year_irr
write.csv(
  aging_nb_year_irr,
  "output/tables/negative_binomial_year_irr.csv"
)

#8.加入縣市與年度固定效果
aging_nb_fe <- MASS::glm.nb(
  發生數 ~ 老年人口比例 +
    factor(年別) +
    factor(縣市別) +
    offset(log(總人口)),
  data = tb_model_data
)
summary(aging_nb_fe)

#計算IRR
aging_nb_fe_irr <- exp(
  cbind(
    IRR = coef(aging_nb_fe),
    confint.default(aging_nb_fe)
  )
)
aging_nb_fe_irr
write.csv(
  aging_nb_fe_irr,
  "output/tables/negative_binomial_fe_irr.csv"
)

#9.檢查縣市固定效果模型的過度離散
dispersion_fe <- deviance(aging_nb_fe) /
  df.residual(aging_nb_fe)
dispersion_fe

#10.比較模型 AIC
AIC(
  aging_nb,
  aging_nb_year,
  aging_nb_fe
)

#10.殘差診斷
par(mfrow = c(2, 2))
plot(aging_nb_fe)
par(mfrow = c(1, 1))

png(
  "output/figures/negative_binomial_fe_diagnostics.png",
  width = 1200,
  height = 1000,
  res = 150
)

par(mfrow = c(2, 2))
plot(aging_nb_fe)

dev.off()

par(mfrow = c(1, 1))