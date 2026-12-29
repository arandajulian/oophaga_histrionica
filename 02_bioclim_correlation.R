install.packages("terra")

library(terra)

install.packages("corrplot")

library(corrplot)

bio_files<-list.files(
  "C:/Users/Julian David A/OneDrive - Universidad Santo Tomás/Documentos/Modelo de nicho/Bio_maxent",
  pattern = "\\.tif$",
  full.names = TRUE
)

bio_files

bios<-rast(bio_files)
bios

crs(bios)
res(bios)
ext(bios)
names(bios)

set.seed(123)
vals<-spatSample(
  bios,
  size = 10000,
  method = "random",
  na.rm = TRUE
)

vals_df<-as.data.frame(vals)

cor_matrix<-cor(vals_df)
round(cor_matrix,2)

corrplot(cor_matrix, method = "color", type = "upper", tl.cex = 0.8)