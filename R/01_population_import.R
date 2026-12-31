library(readxl)
library(dplyr)

file_path<-"data/raw/taiwan_population_clean.xlsx"
pop_all<-read_excel(
  file_path,
  sheet="all"
)
#初步檢查
head(pop_all)
glimpse(pop_all)
dim(pop_all)
names(pop_all)

