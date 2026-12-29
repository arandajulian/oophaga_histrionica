library(terra)

ruta_entrada <- "C:/Users/Julian David A/Downloads/biofinal"
ruta_salida <- "C:/Users/Julian David A/Downloads/biofinalfinal"

archivos_tif <- list.files(ruta_entrada, pattern = "\\.tif$", full.names = TRUE)
capas <- rast(archivos_tif)

# REGLA DE ORO: Cambiar todos los 'nan' por -9999
for(i in 1:nlyr(capas)){
  nombre_archivo <- paste0(ruta_salida, "/", names(capas)[i], ".asc")
  # Escribimos el archivo forzando que los nulos sean el estándar de MaxEnt
  writeRaster(capas[[i]], 
              filename = nombre_archivo, 
              filetype = "AAIGrid", 
              NAflag = -9999, 
              overwrite = TRUE)
}

print("Limpieza de NaNs terminada. Ahora sí son archivos numéricos puros.")