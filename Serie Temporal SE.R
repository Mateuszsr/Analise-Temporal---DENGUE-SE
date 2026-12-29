dados <- read.csv(file.choose())
library(dplyr)
library(tidyr)
library(lubridate)

dados_longos <- dados %>%
  pivot_longer(cols = Jan:Dez, names_to = "Mes", values_to = "Casos") %>%
  mutate(Data = paste(Ano.notificação, Mes, sep = "-"),
         Data = as.Date(paste0(Data, "-01"), format = "%Y-%b-%d"))

library(zoo)

dados_longos$Casos_suavizados <- rollmean(dados_longos$Casos, 12, fill = NA, align = "center")

library(ggplot2)

ggplot(dados_longos, aes(x = Data, y = Casos)) +
  geom_line() +
  theme_minimal() +
  labs(title = "Casos de Dengue em Sergipe (2007-2024)",
       x = "Ano", y = "Casos de Dengue")

library(forecast)

ts_dengue <- ts(dados_longos$Casos, start = c(2007, 1), frequency = 12)

decomposicao <- decompose(ts_dengue)
plot(decomposicao)

library(tseries)
adf.test(ts_dengue)

modelo_arima <- auto.arima(ts_dengue)
summary(modelo_arima)

previsao <- forecast(modelo_arima, h = 12) # Previsão para os próximos 12 meses
plot(previsao)

previsao_treino <- fitted(modelo_arima)

# Calcular o MAPE para o conjunto de treino
mape_interno <- mean(abs((dados_longos$Casos[1:length(previsao_treino)] - previsao_treino) / dados_longos$Casos[1:length(previsao_treino)]) * 100)
mape_interno

ts_dengue_suavizados <- ts(dados_longos$Casos_suavizados, start = c(2007, 1), frequency = 12)

decomposicao_suavizada <- decompose(ts_dengue_suavizados)
plot(decomposicao_suavizada)

# Remover valores NA antes de aplicar o teste ADF
ts_dengue_suavizados <- na.omit(ts_dengue_suavizados)
adf.test(ts_dengue_suavizados)

modelo_arima_suavizados <- auto.arima(ts_dengue_suavizados)
summary(modelo_arima_suavizados)

previsao_suavizados <- forecast(modelo_arima_suavizados, h = 12) # Previsão para os próximos 12 meses
plot(previsao_suavizados)
