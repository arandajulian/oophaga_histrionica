packages <- c(
  "dplyr",
  "readr",
  "sf",
  "rgbif",
  "CoordinateCleaner",
  "rnaturalearth"
)

installed <- packages%in%rownames(installed.packages())
if (any(!installed)) {
   install.packages(packages[!installed])
}

lapply(packages, library, character.only=TRUE)

gbif<-read_tsv("C:/Users/Julian David A/Downloads/Oophaga Colombia/occurrence.txt",
               show_col_types = FALSE)

problems(gbif)

summary(gbif$decimalLatitude)
summary(gbif$decimalLongitude)

gbif_sel<-gbif%>%
  select(
    species,
    decimalLatitude,
    decimalLongitude,
    countryCode,
    basisOfRecord
  ) %>%
  filter(
    !is.na(decimalLatitude),
    !is.na(decimalLongitude)
  )

nrow(gbif_sel)

gbif_clean<-clean_coordinates(
  x=gbif_sel,
  lon = "decimalLongitude",
  lat = "decimalLatitude",
  species = "species",
  tests = c("capitals","centroids","equal","zeros","seas")
)

summary(gbif_clean$.summary)

gbif_clean2<-gbif_clean%>%
  filter(.summary == TRUE)

nrow(gbif_clean2)

gbif_co<-gbif_clean2%>%
  filter(countryCode =="CO")

nrow(gbif_co)

install.packages("spThin")
library(spThin)

thin_data<-gbif_co%>%
  select(species, decimalLatitude, decimalLongitude) %>%
  rename(
    SPECIES = species,
    LAT = decimalLatitude,
    LONG = decimalLongitude
  )
  
set.seed(123)

thin_result<-thin(
  loc.data = thin_data,
  lat.col = "LAT",
  long.col = "LONG",
  spec.col = "SPECIES",
  thin.par = 1, #va a eliminar puntos ubicados en el mismo km
  reps = 1,
  locs.thinned.list.return = TRUE,
  write.files = FALSE
)

gbif_thin<-thin_result[[1]]
nrow(gbif_thin)

maxent_points<-gbif_thin %>%
  rename(
    longitude = Longitude,
    latitude = Latitude
  )

head(maxent_points)
nrow(maxent_points)

write.csv(
  maxent_points,
  "C:/Users/Julian David A/Downloads/maxent/Oophaga_histrionica_MaxEnt_points.csv",
  row.names = FALSE
)


  