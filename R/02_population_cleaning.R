library(dplyr)

#檢查缺失值
colSums(is.na(pop_all))
#檢查重複資料
pop_all%>%count(年份,區域別,性別)%>%filter(n!=1)
#檢查年度性別資料筆數
pop_all %>%
  count(年份, 性別)
#檢查性別分類
pop_all %>%
  count(性別)
#各組年齡人口加總是否等於總人口
pop_all%>%
  mutate(
    年齡加總=`0-44歲`+`45-64歲`+`65歲以上`,
    差異=總計-年齡加總
  )%>%
  filter(差異!=0)
#是否有異常值
pop_all%>%
  filter(
    總計<=0|
      `0-44歲`<0|
      `45-64歲`<0|
      `65歲以上`<0
  )