# Dengue em Sergipe entre 2007 e 2024

**Como o pico de 2008 aparece na série mensal e o que se perde ao suavizar os dados?**

Analisei as notificações mensais de dengue em Sergipe com dados do DATASUS. O pico de 2008 se destaca na série original. Ao calcular uma média móvel de 12 meses, esse pico se distribui por várias observações. A curva facilita a leitura de movimentos mais longos, mas esconde parte da intensidade e do momento dos surtos.

[Relatório original em PDF](Análise_Temporal___DENGUE_SE.pdf) · [Código em R](Serie%20Temporal%20SE.R) · [Portfólio](https://github.com/Mateuszsr)

## Duas formas de observar o mesmo período

| Notificações mensais | Média móvel de 12 meses |
| --- | --- |
| ![Série mensal e projeção do modelo sazonal](ARIMA%20-%20SE.png) | ![Série suavizada e projeção do modelo sazonal](ARIMA%20SUAVIZADO%20-%20SE.png) |
| Cada ponto representa um mês. | Cada ponto resume um ano de observações. |

Para investigar se um padrão se repete ao longo do ano, usei a decomposição da série mensal em tendência, sazonalidade e resíduo. A média móvel de 12 meses atenua também o ciclo anual. Por isso, a série original é a referência para estudar diferenças entre meses.

## O que os modelos mostram

Ajustei um ARIMA sazonal a cada série com `forecast::auto.arima()` e gerei projeções de 12 passos mensais. O período sazonal de 12 representa um ano.

| Série modelada | Modelo selecionado | MAPE no treino |
| --- | --- | ---: |
| Notificações mensais | ARIMA(3,0,2)(2,0,0)[12] | 233,23% |
| Média móvel centrada | ARIMA(1,1,1)(2,0,1)[12] | 16,20% |

Os valores vêm dos resumos dos modelos no relatório. O MAPE mede o erro absoluto em relação ao valor observado, em média percentual. Meses com poucas notificações podem gerar erros percentuais altos.

**O que significa o resultado de 16,20%?** Ele mede o ajuste à média móvel no período usado para estimar o modelo. Os dois modelos têm alvos diferentes. A tabela não demonstra que a suavização melhora a previsão de notificações futuras.

A média centrada usa meses posteriores ao ponto calculado e deixa lacunas nas extremidades. Assim, as duas projeções começam em datas diferentes. Para avaliar a previsão de casos mensais, o próximo passo seria reservar os últimos 12 meses, ajustar o modelo apenas ao histórico anterior e comparar o erro em casos com uma referência simples que repete o mesmo mês do ano anterior.

## Como executar

O CSV consolidado não está incluído no repositório. O estudo reuniu duas extrações do DATASUS, de 2007 a 2013 e de 2014 a 2024.

1. Prepare um CSV separado por vírgulas, com uma linha por ano em ordem crescente, a coluna `Ano.notificação` e as colunas de `Jan` a `Dez` em ordem cronológica. Exclua linhas de totais e confira se meses sem informação foram distinguidos de meses com zero notificações.
2. Instale as dependências no R.

```r
install.packages(c("dplyr", "tidyr", "lubridate", "zoo", "ggplot2", "forecast", "tseries"))
```

3. Abra o script no RStudio, execute os blocos em ordem e selecione o CSV quando solicitado. Confira se o R reconhece as abreviações dos meses em português.
4. Consulte o resumo de cada modelo para ver os erros de treino. O cálculo manual de `mape_interno` no script cobre apenas a série original.
