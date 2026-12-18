# ==============================================================================
# TITLE: Visual analytics of hotel bookings data
# AUTHOR: Julià Minguillón
# DATE: September 2026
# ==============================================================================

# NOTE: this tutorial uses R + RStudio + some R packages to show the potential
# of using data visualization for inspecting and analyzing a data set. 
# We strongly recommend you to explore the following links to install software:
# 1) RStudio: https://posit.co/downloads/
# 2) ggplot2: https://ggplot2.tidyverse.org/
# 3) extensions: https://exts.ggplot2.tidyverse.org/gallery/



#PREGUNTAS INICIALES PLANTEADAS:
  # - ¿Qué proporción de reservas se cancela?
  # - ¿Qué características de las reservas están asociadas a la cancelación?
  # - ¿Qué países de procedencia presentan mayores tasas de cancelación?

# ------------------------------------------------------------------------------
# 1. LOAD PACKAGES
# ------------------------------------------------------------------------------

# install.packages(c(
#   "ggplot2",
#   "ggstatsplot",
#   "marimekko",
#   "fitdistrplus",
#   "MASS",
#   "survival",
#   "tidyverse",
#   "lubridate",
#   "countrycode"
# ))

library("ggplot2")
library("ggstatsplot")
library("marimekko")
library("fitdistrplus")
library("MASS")
library("survival")
library("tidyverse")
library("lubridate")
library("countrycode")

# ------------------------------------------------------------------------------
# 2. DATA LOADING AND DIMENSIONS (N x M)
# ------------------------------------------------------------------------------

# We read the dataset in CSV format, with 119,390 rows and 32 columns:
x <- read.csv("hotel_bookings.csv", stringsAsFactors = TRUE)
dim(x)

# ------------------------------------------------------------------------------
# 3. DATA CLEANSING & NUMERICAL VARIABLES
# ------------------------------------------------------------------------------

# First, we'll inspect the data using the summary() function included in R:
summary(x)

# Some unexpected (outliers?) values for several variables can be observed.
# For instance:
# 1) A maximum of 55 in 'adults'
# 2) A maximum of 10 in 'children' (including also missing values)
# 3) A maximum of 10 in 'babies'
# 4) Negative values in the average daily rate ('adr') or very high

# Let's visualize the histogram of the variable 'adults' using ggplot2:
g=ggplot(data = x, aes(x = adults)) +
  geom_histogram(binwidth = 1, colour = "black", fill = "lightgray") +
  theme_light() +
  labs(title = "Distribution of Adults per Booking", x = "Number of Adults", y = "Count")
print(g)

# To analyze extreme values, we can map sorted observations to an index sequence:
g=ggplot(data = data.frame(index = 1:nrow(x), adults = sort(x$adults)), aes(x = index, y = adults)) +
  geom_point(alpha = 0.5, color = "darkblue") +
  theme_light() +
  labs(title = "Sorted Values of Adults", x = "Sorted Index", y = "Number of Adults")
print(g)

# Since this is an integer variable, we can use table() to see precise values:
table(x$adults, useNA="always")

# Remove all rows with reservations for 5 or more adults:
x <- x[x$adults < 5, ]

# Repeat this process with variables 'children' and 'babies' (Threshold < 5)
table(x$children, useNA = "always")
table(x$babies, useNA = "always")

# Replace NAs in children early so filtering doesn't drop them inadvertently
x[is.na(x$children),'children'] <- 0

# Filter out values 5 or greater
x <- x[x$children < 5 & x$babies < 5, ]

# Plot sorted values for 'adr' (average daily rate) using ggplot2:
g=ggplot(data = data.frame(index = 1:nrow(x), adr = sort(x$adr)), aes(x = index, y = adr)) +
  geom_point(alpha = 0.3, color = "darkred") +
  theme_light() +
  labs(title = "Sorted Average Daily Rate (ADR)", x = "Sorted Index", y = "ADR")
print(g)

# Eliminate extreme outliers and unexplained negative values and free stays (0):
x <- x[x$adr > 0 & x$adr < 1000, ]

# Improve the ADR histogram graph (Adequate titles, axis, etc.)
g=ggplot(data = x, aes(x = adr)) + 
  geom_histogram(bins = 60, colour = "white", fill = "steelblue") +
  theme_minimal() +
  labs(
    title = "Distribution of Average Daily Rate (ADR)",
    subtitle = "Cleaned dataset excluding outliers above $1,000",
    x = "Average Daily Rate (Euro)",
    y = "Number of Bookings"
  ) +
  scale_x_continuous(labels = scales::dollar_format(prefix = "€"))
print(g)

# Apply standard operational filters to clean remaining operational noise,
# we remove reservations with no people or for zero days:
x <- x[(x$stays_in_week_nights + x$stays_in_weekend_nights) > 0 & 
       (x$adults + x$children + x$babies) > 0, ]

# Estimate the distribution parameters visually, which are the nearest
# candidates?:
descdist(x$adr, boot = 1000)

fit_weibull <- fitdist(x$adr, "weibull")
fit_gamma <- fitdist(x$adr, "gamma")
fit_lognormal <- fitdist(x$adr, "lnorm")

denscomp(list(fit_weibull, fit_gamma, fit_lognormal), main = "Histogram and Theoretical Densities", plotstyle = "ggplot", breaks=100)

cdfcomp(list(fit_weibull, fit_gamma, fit_lognormal), main = "Histogram and Theoretical Densities", plotstyle = "ggplot", breaks=100)

# which distribution fits better?
gofstat(list(fit_weibull, fit_gamma, fit_lognormal), 
         fitnames = c("Weibull", "Gamma", "Lognormal"))
         
# ------------------------------------------------------------------------------
# 4. CATEGORICAL VARIABLES
# ------------------------------------------------------------------------------

# Compare cost distribution between City Hotels and Resorts:
g=ggplot(data = x, aes(x = adr, fill = hotel)) + 
  geom_histogram(bins = 50, colour = "black", alpha = 0.7, position = "identity") +
  theme_light() +
  labs(title = "ADR Distribution by Hotel Type", x = "ADR", y = "Count")
print(g)

# Using a violin plot to see density detail alongside boxplot quartiles:
g=ggplot(data = x, aes(x = hotel, y = adr, fill = hotel)) + 
  geom_violin(alpha = 0.5) + 
  geom_boxplot(width = .1, outliers = FALSE) +
  coord_flip() + 
  theme_light() +
  labs(title = "ADR Density Comparison", x = "Hotel Type", y = "ADR")
print(g)

# Automated comparative statistical analysis with ggstatsplot, are 
# there differences in price depending on hotel type?
# Ask an AI how to interpret the results, is there a significant 
# difference between hotel types? 
g=ggbetweenstats(data = x, x = hotel, y = adr, type="nonparametric")
print(g)

# Focus on high-volume tourist origins (countries with at least 1000 bookings)
# NOTE: xx is used as a subset of x, but this naming convention is not
# recommended
# NOTE: some countries are not recognized

x$country=as.character(x$country)

sapply(names(table(x$country)),function(x) { 
  countrycode(x, origin="iso3c", destination="country.name.en")})

x[x$country=="CN",'country']="CHN"
x[x$country=="TMP",'country']="TLS"
x[x$country=="NULL",'country']=NA 

x$country=as.character(droplevels(as.factor(x$country)))

xx <- x %>% group_by(country) %>% mutate(pais = n()) %>% filter(pais >= 1000)
xx$country <- factor(xx$country)

g=ggplot(data = xx, aes(x = reorder(country, -pais))) + 
  geom_bar(stat = "count", aes(fill = hotel)) +
  theme_light() + 
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1)) +
  labs(title = "Top Origin Countries (>100 bookings)", x = "Country", y = "Count")
print(g)

# Are there differences in cancellation rates between residents 
# of Portugal (PRT) and the rest? some NAs arise!
x <- x %>% mutate(is_local = 
                  ifelse(country == "PRT", "Portugal Resident", "International"))

g=ggplot(data = x, aes(x = is_local, fill = as.factor(is_canceled))) +
  geom_bar(position = "fill") +
  theme_light() +
  labs(title = "Cancellation Proportions: Local vs International", x = "Guest Origin", y = "Proportion", fill = "Canceled (1=Yes)") +
  scale_y_continuous(labels = scales::percent)
print(g)

# Check relationship between cancellation and hotel types using a marimekko chart:
x$is_canceled <- as.factor(x$is_canceled)

g=ggplot(data = x) + 
  geom_marimekko(aes(fill = hotel),
                 formula = ~ hotel | is_canceled) +
  theme_marimekko() +
  labs(title = "Marimekko Plot: Cancellation by Hotel Type")
print(g)

# Which other type of graph could be used to represent this data?
# A 100% stacked bar chart alternative for clear percentage view
g=ggplot(data = x, aes(x = hotel, fill = is_canceled)) +
  geom_bar(position = "fill") +
  theme_minimal() +
  labs(title = "Proportional Cancellation Rate by Hotel Type", x = "Hotel Type", y = "Percentage", fill = "Canceled") +
  scale_y_continuous(labels = scales::percent)
print(g)

# Visualizing cancellation trends by high-volume country (>1000 bookings):
g=ggplot(data = xx) + 
  geom_marimekko(aes(fill = is_canceled),
                 formula = ~ country | is_canceled) +
  theme_marimekko() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1)) +
  labs(title = "Marimekko: Cancellation by Country")
print(g)

# Improve the previous graph to make it more understandable
country_rates <- xx %>% 
  group_by(country) %>% 
  summarise(cancel_rate = mean(is_canceled == 1), count = n()) %>%
  arrange(-cancel_rate)

xx$country <- factor(xx$country, levels = country_rates$country)

g=ggplot(data = xx) + 
  geom_marimekko(aes(fill = is_canceled),
                 formula = ~ country | is_canceled) +
  geom_marimekko_label(aes(label = paste0(round(after_stat(.proportion) * 100, 1), "%"))) +
  theme_marimekko() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1)) +
  labs(title = "Sorted Marimekko: Countries Ordered by Cancellation Rate", 
       x = "Country Origin", fill = "Canceled Status")
print(g)

# ------------------------------------------------------------------------------
# 5. TIME-SERIES TRENDS
# ------------------------------------------------------------------------------
# Convert date components into a single timeline using lubridate:
x$dia <- as_date(paste0(x$arrival_date_year, '-', x$arrival_date_month, '-', x$arrival_date_day_of_month))

g=ggplot(data = x, aes(x = dia, color = as.factor(arrival_date_year))) + 
  geom_freqpoly(binwidth = 1) + 
  scale_color_manual(values = c("2015" = "tomato", "2016" = "mediumseagreen", "2017" = "royalblue")) + 
  theme_light() + 
  labs(title = "Daily Booking Arrivals Over Time", x = "Arrival Date", y = "Daily Total", color = "Year")
print(g)

# Improve and split the above graph by hotel type or country of origin:
g=ggplot(data = x, aes(x = dia, color = hotel)) + 
  geom_freqpoly(binwidth = 7) + # Grouped by week for smoother trends
  facet_wrap(~hotel, ncol = 1, scales = "free_y") +
  theme_minimal() + 
  labs(title = "Weekly Arrival Trends Split by Hotel Type", x = "Arrival Date", y = "Weekly Volume") +
  theme(legend.position = "none")
print(g)

# Locating peak volume dates:
max(table(x$dia))
which.max(table(x$dia))
sort(table(x$dia), decreasing = T)[1:10]

# ------------------------------------------------------------------------------
# 6. FEATURE ENGINEERING: RULE-BASED CLASSIFICATION
# ------------------------------------------------------------------------------

# NOTE: stays_in_week_nights and stays_in_weekend_nights are not reliable
x$durada <- x$stays_in_week_nights + x$stays_in_weekend_nights
x$durada_OK=ifelse(x$durada<8,x$durada,"8+")

# 1=Monday, 2=Tuesday, ..., 7=Sunday
x$wdia=wday(x$dia, week_start=1, label=T)

# Relationship between length of stay, type of hotel and day of the week 
g=ggplot(x, aes(x=wdia))+
  geom_histogram(stat="count", alpha=0.8, aes(color=hotel))+facet_grid(hotel ~ durada_OK)
print(g)

g=ggplot(x, aes(x=durada_OK))+
  geom_histogram(stat="count", alpha=0.8, aes(color=hotel))+facet_grid(hotel ~ wdia)
print(g)

# type of stay
x$tipo <- "unknown"
x$tipo[wday(x$dia, week_start=7) %in% c(1,2,3,4,5) & 
       wday(x$dia, week_start=7)-1+x$durada <= 5] <- "work"
x$tipo[wday(x$dia, week_start=7) %in% c(5,6,7) & 
       wday(x$dia, week_start=7)-1+x$durada-4 <= 4] <- "weekend"
x$tipo[wday(x$dia, week_start=7) %in% c(1,7) &
       x$durada==7] <- "1 week package"
x$tipo[x$durada > 7] <- "vacation"

table(x$tipo)

# other possible variations:
#
# traveling with or without kids / time of year
# country of origin, EU vs World

# ------------------------------------------------------------------------------

# FINAL NOTE: Students should explore adding demographic or economic data
# to complete their own stories. Reference primary workflow design papers 
# can be found here:
# https://ieeexplore.ieee.org/stamp/stamp.jsp?arnumber=10891192



# ------------------------------------------------------------------------------
# 5. EDA
# ------------------------------------------------------------------------------

dim(x)
summary(x)
str(x)

# ------------------------------------------------------------------------------
# 5.1. Anàlisi de cancel·lacions (opció B)
# ------------------------------------------------------------------------------

# Cancelaciones por tipo de hotel
prop.table(table(x$hotel, x$is_canceled), margin = 1)

# Cancelaciones por segmento de mercado
prop.table(table(x$market_segment, x$is_canceled), margin = 1)

# Cancelaciones por tipo de depósito
prop.table(table(x$deposit_type, x$is_canceled), margin = 1)

# Cancelaciones de clientes recurrentes
prop.table(table(x$is_repeated_guest, x$is_canceled), margin = 1)



# ------------------------------------------------------------------------------
# 5.2. Caracterització del turista (opció A)
# ------------------------------------------------------------------------------

clientes <- x[x$is_canceled == "0", ]

clientes$total_huespedes <-
  clientes$adults + clientes$children + clientes$babies

# Número de huéspedes por reserva y tipo de hotel
prop.table(table(clientes$hotel, clientes$total_huespedes), margin = 1)

# Régimen alimenticio por tipo de hotel
prop.table(table(clientes$hotel, clientes$meal), margin = 1)

# Habitación reservada por tipo de hotel
prop.table(table(clientes$hotel, clientes$reserved_room_type), margin = 1)



# ------------------------------------------------------------------------------
# ESCOGEMOS B
# Seguimos con: explorcacion de los resultados desde este primsa
# ------------------------------------------------------------------------------

# 1. Contexto: ¿Cuál es la magnitud del problema? (is_canceled vs hotel)

tasas <- x %>%
  group_by(hotel, is_canceled) %>%
  summarise(n = n(), .groups = "drop") %>%
  group_by(hotel) %>%
  mutate(proporcion = n / sum(n))

ggplot(tasas, aes(x = hotel, y = proporcion, fill = is_canceled)) +
  geom_col() +
  geom_text(
    aes(label = scales::percent(proporcion, accuracy = 0.1)),
    position = position_stack(vjust = 0.5),
    color = "white",
    size = 5
  ) +
  scale_y_continuous(labels = scales::percent) +
  scale_fill_manual(
    values = c("steelblue", "tomato"),
    labels = c("No cancelada", "Cancelada")
  ) +
  labs(
    title = "Cancelaciones por tipo de hotel",
    x = "Hotel",
    y = "Proporción de reservas",
    fill = "Estado"
  ) +
  theme_minimal()




# 2. Factores asociados: ¿Qué características están asociadas a una mayor tasa de cancelación? (correlaciones)

# 2.1. Pearson CORR para variables numéricas
# (Pearson ens indica la intensitat i la direcció de la correlació lineal)
variables_num <- c(
  "lead_time",
  "adr",
  "durada",
  "adults",
  "children",
  "babies",
  "is_repeated_guest",
  "previous_cancellations",
  "previous_bookings_not_canceled"
)

correlaciones <- data.frame(
  variable = variables_num,
  correlacion = sapply(variables_num, function(v) {
    cor(x[[v]], as.numeric(x$is_canceled == "1"),
        use = "complete.obs")
  })
)

ggplot(correlaciones,
       aes(x = reorder(variable, correlacion),
           y = correlacion)) +
  geom_col(aes(fill = correlacion > 0)) +
  geom_text(
    aes(label = sprintf("%.2f", correlacion),
        hjust = ifelse(correlacion > 0, -0.2, 1.2)),
    size = 4
  ) +
  coord_flip() +
  scale_fill_manual(values = c("tomato","steelblue")) +
  scale_y_continuous(expand = expansion(mult = 0.15)) +
  labs(
    title = "Correlación de Pearson con la cancelación",
    x = NULL,
    y = "Coeficiente de correlación"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

variables_cat <- c(
  "hotel",
  "country",
  "market_segment",
  "distribution_channel",
  "deposit_type",
  "customer_type",
  "arrival_date_month",
  "reserved_room_type",
  "meal"
)

asociaciones <- data.frame(
  variable = variables_cat,
  asociacion = sapply(variables_cat, function(v) {
    cramer_v(x[[v]], x$is_canceled)
  })
)


# 2.2. V de Carmér para variables categoricas
# (Cramér ens indica la intensitat de l'associació, però no la direcció, Per això les representem per separat.)
# Función para calcular la V de Cramér
cramer_v <- function(a, b) {
  tabla <- table(a, b)
  tabla <- tabla[rowSums(tabla) > 0,
                 colSums(tabla) > 0, drop = FALSE]
  
  if (min(dim(tabla)) < 2) return(NA_real_)
  
  chi2 <- suppressWarnings(
    chisq.test(tabla, correct = FALSE)$statistic
  )
  
  sqrt(as.numeric(chi2) /
         (sum(tabla) * (min(dim(tabla)) - 1)))
}

variables_cat <- c(
  "hotel",
  "country",
  "market_segment",
  "distribution_channel",
  "deposit_type",
  "customer_type",
  "arrival_date_month",
  "reserved_room_type",
  "meal"
)

asociaciones <- data.frame(
  variable = variables_cat,
  asociacion = sapply(variables_cat, function(v) {
    cramer_v(x[[v]], x$is_canceled)
  })
)

ggplot(asociaciones,
       aes(x = reorder(variable, asociacion),
           y = asociacion)) +
  geom_col(fill = "steelblue") +
  geom_text(
    aes(label = sprintf("%.2f", asociacion)),
    hjust = -0.2,
    size = 4
  ) +
  coord_flip() +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(
    title = "Asociación con la cancelación",
    x = NULL,
    y = "V de Cramér"
  ) +
  theme_minimal()



# 3. Análisis multivariante: ¿Se mantienen estas diferencias al considerar otras variables?(matrix de interaccciones)

# Agrupación de la antelación en intervalos (días)
x$lead_time_group <- cut(
  x$lead_time,
  breaks = c(-1, 7, 30, 90, 180, Inf),
  labels = c("0-7", "8-30", "31-90", "91-180", "180+")
)

variables <- c(
  "is_canceled",
  "deposit_type",
  "country",
  "market_segment",
  "lead_time_group",
  "hotel"
)

# Matriz de asociaciones (V de Cramér)
matriz <- outer(
  variables, variables,
  Vectorize(function(a, b) {
    cramer_v(x[[a]], x[[b]])
  })
)

rownames(matriz) <- variables
colnames(matriz) <- variables

matriz_df <- as.data.frame(as.table(matriz))

# Heatmap
n <- length(variables)

par(mar = c(9, 9, 3, 2))

image(
  1:n, 1:n, matriz[, n:1],
  col = colorRampPalette(c("white", "steelblue"))(100),
  zlim = c(0, 1),
  axes = FALSE,
  xlab = "",
  ylab = "",
  main = "Matriz de asociaciones (V de Cramér)"
)

axis(1, at = 1:n, labels = variables, las = 2)
axis(2, at = 1:n, labels = rev(variables), las = 2)

# Valores dentro de las celdas
for (i in 1:n) {
  for (j in 1:n) {
    text(i, n - j + 1, sprintf("%.2f", matriz[i, j]))
  }
}

box()




# Matriz de correlaciones de Pearson
datos_num <- x[, variables_num]

datos_num$is_canceled <- as.numeric(x$is_canceled == "1")

matriz_pearson <- cor(datos_num, use = "complete.obs")

# Heatmap
n <- ncol(matriz_pearson)
nombres <- colnames(matriz_pearson)

par(mar = c(14, 14, 3, 2))

image(
  1:n, 1:n, matriz_pearson[, n:1],
  col = colorRampPalette(c("tomato", "white","steelblue" ))(101),
  zlim = c(-1, 1),
  axes = FALSE,
  xlab = "",
  ylab = "",
  main = "Matriz de correlaciones de Pearson"
)

axis(1, at = 1:n, labels = nombres, las = 2, cex.axis = 0.8)
axis(2, at = 1:n, labels = rev(nombres), las = 2, cex.axis = 0.8)

for (i in 1:n) {
  for (j in 1:n) {
    text(i, n - j + 1,
         sprintf("%.2f", matriz_pearson[i, j]),
         cex = 0.8)
  }
}

box()



# ------------------------------------------------------------------------------
# 4. PROFUNDIZACIÓN EN LOS FACTORES ASOCIADOS A LA CANCELACIÓN
# ------------------------------------------------------------------------------

# Selección de países con al menos 1000 reservas
paises <- x %>%
  dplyr::filter(!is.na(country)) %>%
  dplyr::group_by(country) %>%
  dplyr::filter(n() >= 1000) %>%
  dplyr::ungroup()

# Agrupación de la antelación
x$lead_time_group <- cut(
  x$lead_time,
  breaks = c(-1, 7, 30, 90, 180, Inf),
  labels = c("0-7", "8-30", "31-90", "91-180", "181+")
)

# Agrupación de los cuatro factores seleccionados
tasas <- dplyr::bind_rows(
  data.frame(
    variable = "Depósito",
    grupo = as.character(x$deposit_type),
    cancelada = x$is_canceled == "1"
  ),
  data.frame(
    variable = "País",
    grupo = paises$country,
    cancelada = paises$is_canceled == "1"
  ),
  data.frame(
    variable = "Segmento",
    grupo = as.character(x$market_segment),
    cancelada = x$is_canceled == "1"
  ),
  data.frame(
    variable = "Antelación",
    grupo = as.character(x$lead_time_group),
    cancelada = x$is_canceled == "1"
  )
)

# Cálculo de las tasas de cancelación
tasas <- tasas %>%
  dplyr::group_by(variable, grupo) %>%
  dplyr::summarise(
    n = dplyr::n(),
    tasa = mean(cancelada),
    .groups = "drop"
  )

# Visualización conjunta de los cuatro factores
ggplot(
  tasas %>% dplyr::filter(n >= 30),
  aes(x = tasa, y = reorder(grupo, tasa))
) +
  geom_col(fill = "steelblue", width = 0.7) +
  geom_text(
    aes(label = scales::percent(tasa, accuracy = 0.1)),
    hjust = -0.15,
    size = 3.5
  ) +
  facet_wrap(~variable, scales = "free_y", ncol = 2) +
  scale_x_continuous(
    labels = scales::percent,
    limits = c(0, 1.15),
    breaks = seq(0, 1, 0.25)
  ) +
  labs(
    title = "Tasa de cancelación por factor",
    x = "Tasa de cancelación",
    y = NULL
  ) +
  theme_minimal() +
  theme(
    panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank(),
    strip.text = element_text(face = "bold", size = 12)
  )





# ------------------------------------------------------------------------------
# 5. INTERACCIONES ENTRE FACTORES
# ------------------------------------------------------------------------------

# Función para calcular las tasas de cancelación cruzadas
cruzar_factores <- function(datos, var1, var2, titulo) {
  
  tabla <- data.frame(
    grupo1 = as.character(datos[[var1]]),
    grupo2 = as.character(datos[[var2]]),
    cancelada = datos$is_canceled == "1"
  )
  
  tabla %>%
    dplyr::group_by(grupo1, grupo2) %>%
    dplyr::summarise(
      n = dplyr::n(),
      tasa = mean(cancelada),
      .groups = "drop"
    ) %>%
    dplyr::filter(n >= 30) %>%
    dplyr::mutate(interaccion = titulo)
}

# Combinación de todos los factores
interacciones <- dplyr::bind_rows(
  cruzar_factores(paises, "deposit_type", "country", "Depósito - País"),
  cruzar_factores(paises, "market_segment", "country", "Segmento - País"),
  cruzar_factores(paises, "lead_time_group", "country", "Antelación - País"),
  cruzar_factores(x, "deposit_type", "market_segment", "Depósito - Segmento"),
  cruzar_factores(x, "deposit_type", "lead_time_group", "Depósito - Antelación"),
  cruzar_factores(x, "lead_time_group", "market_segment", "Antelación - Segmento")
)

# Orden de los subplots
interacciones$interaccion <- factor(
  interacciones$interaccion,
  levels = c(
    "Depósito - País",
    "Segmento - País",
    "Antelación - País",
    "Depósito - Segmento",
    "Depósito - Antelación",
    "Antelación - Segmento"
  )
)

# Agrupación de las tasas para la escala de color
interacciones$intensidad <- cut(
  interacciones$tasa,
  breaks = c(0, 0.25, 0.50, 0.75, 1),
  include.lowest = TRUE,
  labels = c("0-25%", "25-50%", "50-75%", "75-100%")
)

# Visualización conjunta
# Orden cronológico de los intervalos
ordenar <- function(v) {
  intervalos <- c("0-7", "8-30", "31-90", "91-180", "181+")
  factor(v, levels = c(intervalos, sort(setdiff(unique(v), intervalos))))
}

interacciones$grupo1 <- ordenar(interacciones$grupo1)
interacciones$grupo2 <- ordenar(interacciones$grupo2)

ggplot(interacciones, aes(x = grupo1, y = grupo2)) +
  geom_tile(aes(fill = intensidad), color = "white") +
  geom_text(
    aes(label = sprintf("%.1f", tasa * 100),
        color = tasa > 0.75),
    size = 2.5
  ) +
  scale_color_manual(
    values = c("black", "white"),
    guide = "none"
  ) +
  scale_fill_manual(
    values = c("#E8F0F7", "#A6C8E0", "#649BC4", "#245780"),
    drop = FALSE
  ) +
  facet_wrap(~interaccion, scales = "free", ncol = 2) +
  labs(
    title = "Tasas de cancelación (%)",
    x = NULL,
    y = NULL,
    fill = "Cancelación"
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1, size = 8),
    axis.text.y = element_text(size = 8),
    panel.grid = element_blank(),
    strip.text = element_text(face = "bold"),
    legend.position = "bottom"
  )



# -----------------------------------
# SACAR DATOS PARA PASARLOS A P5.JS
# -----------------------------------


# Agrupación de la antelación en intervalos
x$lead_time_group <- cut(
  x$lead_time,
  breaks = c(-1, 7, 30, 90, 180, Inf),
  labels = c("0-7", "8-30", "31-90", "91-180", "181+")
)

# Tasa global
round(100 * mean(x$is_canceled == "1"), 1)

# Tasas por antelación
x %>%
  group_by(lead_time_group) %>%
  summarise(
    n = n(),
    tasa = round(100 * mean(is_canceled == "1"), 1)
  )

# Tasas por antelación sin depósito
x %>%
  filter(deposit_type == "No Deposit") %>%
  group_by(lead_time_group) %>%
  summarise(
    n = n(),
    tasa = round(100 * mean(is_canceled == "1"), 1)
  )

# Filtro non refund
# Tasas por antelación con depósito no reembolsable
x %>%
  filter(deposit_type == "Non Refund") %>%
  group_by(lead_time_group) %>%
  summarise(
    n = n(),
    tasa = round(100 * mean(is_canceled == "1"), 1)
  )



## ESTOS RESULTADOS LOS PASAEMOS A P5.PY CON ESTAS VARIABLES:

# let cancelacion_global = 37.5;
# 
# let antelacion = ["0-7", "8-30", "31-90", "91-180", "181+"];
# 
# let tasa_global = [9.7, 28.1, 37.9, 44.9, 57.2];
# 
# let tasa_sin_deposito = [9.2, 26.3, 32.4, 35.0, 38.5];
# 
# let tasa_no_reembolsable = [85.1, 96.6, 99.8, 98.9, 99.9];
