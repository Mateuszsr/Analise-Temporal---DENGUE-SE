# Dengue em Sergipe entre 2007 e 2024

O pico de 2008 é o primeiro detalhe que chama a atenção no gráfico das notificações mensais de dengue em Sergipe. Para observar a evolução da série ao longo dos anos, calculei também uma média móvel centrada de 12 meses. Com isso, o pico se dilui entre vários meses e fica mais difícil identificar quando o surto atingiu o máximo.

[Relatório original em PDF](Análise_Temporal___DENGUE_SE.pdf) · [Código em R](Serie%20Temporal%20SE.R) · [Portfólio](https://github.com/Mateuszsr)

## Série mensal e média móvel

### Notificações por mês

![Série mensal e projeção do modelo sazonal](ARIMA%20-%20SE.png)

### Média móvel centrada de 12 meses

![Série suavizada e projeção do modelo sazonal](ARIMA%20SUAVIZADO%20-%20SE.png)

Cada ponto do segundo gráfico resume 12 meses. Para comparar a altura do pico de 2008, observe também a escala do eixo vertical em cada gráfico.

Para investigar se um padrão se repete ao longo do ano, usei a decomposição da série mensal em tendência, sazonalidade e resíduo. A média móvel de 12 meses atenua também o ciclo anual. Por isso, a série original é a referência para estudar diferenças entre meses.

## Ajuste dos modelos ARIMA

Ajustei um ARIMA sazonal a cada série com `forecast::auto.arima()` e gerei projeções de 12 passos mensais. O período sazonal de 12 representa um ano.

| Série modelada | Modelo selecionado | MAPE no treino |
| --- | --- | ---: |
| Notificações mensais | ARIMA(3,0,2)(2,0,0)[12] | 233,23% |
| Média móvel centrada | ARIMA(1,1,1)(2,0,1)[12] | 16,20% |

Os valores vêm dos resumos dos modelos no relatório. O MAPE mede o erro absoluto em relação ao valor observado, em média percentual. Meses com poucas notificações podem gerar erros percentuais altos.

O erro de 16,20% mede o ajuste à média móvel no período usado para estimar o modelo. Os dois modelos têm alvos diferentes. A tabela não demonstra que a suavização melhora a previsão de notificações futuras.

A média centrada usa meses posteriores ao ponto calculado e deixa lacunas nas extremidades. Assim, as duas projeções começam em datas diferentes. Para avaliar a previsão de casos mensais, o próximo passo seria reservar os últimos 12 meses, ajustar o modelo apenas ao histórico anterior e comparar o erro em casos com uma referência simples que repete o mesmo mês do ano anterior.

## Dados e execução no RStudio

O CSV consolidado não está incluído no repositório. O estudo reuniu duas extrações do DATASUS, de 2007 a 2013 e de 2014 a 2024.

1. Prepare um CSV separado por vírgulas, com uma linha por ano em ordem crescente, a coluna `Ano.notificação` e as colunas de `Jan` a `Dez` em ordem cronológica. Exclua linhas de totais e confira se meses sem informação foram distinguidos de meses com zero notificações.
2. Instale as dependências no R.

```r
install.packages(c("dplyr", "tidyr", "lubridate", "zoo", "ggplot2", "forecast", "tseries"))
```

3. Abra o script no RStudio, execute os blocos em ordem e selecione o CSV quando solicitado. Confira se o R reconhece as abreviações dos meses em português.
4. Consulte o resumo de cada modelo para ver os erros de treino. O cálculo manual de `mape_interno` no script cobre apenas a série original.
