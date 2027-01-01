# Model snapshot

The first 39 definitions are measures. Reviews, Installment Group, Delivery Status and Delivery Bucket are calculated columns. DimDate is a calculated table. See [review notes](review.md) for proposed changes.

## GMV 

```dax
GMV = SUM('public bi_fact_sales'[price])
```

## Customers 

```dax
Customers = DISTINCTCOUNT('public bi_fact_sales'[customer_unique_id])
```

## Orders 

```dax
Orders = DISTINCTCOUNT('public bi_fact_sales'[order_id])
```

## Delivered Orders 

```dax
Delivered Orders = CALCULATE ( [Orders], 'public bi_fact_sales'[order_status] = "delivered" )
```

## Late Orders 

```dax
Late Orders = CALCULATE ( [Orders], 'public bi_fact_sales'[order_status] = "delivered",'public bi_fact_sales'[is_late]=1 )
```

## On Time% 

```dax
On Time% = DIVIDE([Delivered Orders]-[Late Orders],[Delivered Orders])
```

## Items 

```dax
Items = COUNTROWS('public bi_fact_sales')
```

## Items Per Orders 

```dax
Items Per Orders = DIVIDE([Items],[Orders])
```

## Freight 

```dax
Freight = SUM('public bi_fact_sales'[freight_value])
```

## Gross Order Value 

```dax
Gross Order Value = [Freight]+[GMV]
```

## Estimated revenue 

```dax
Estimated revenue = [GMV]*.10
```

## Products 

```dax
Products = DISTINCTCOUNT('public bi_fact_sales'[product_id])
```

## GMV YTD 

```dax
GMV YTD = TOTALYTD([GMV],DimDate[Date])
```

## GMV LY 

```dax
GMV LY = CALCULATE([GMV],SAMEPERIODLASTYEAR(DimDate[Date]))
```

## GMV YOY% 

```dax
GMV YOY% = DIVIDE([GMV]-[GMV LY],[GMV LY])
```

## Rolling 30D GMV 

```dax
Rolling 30D GMV = CALCULATE([GMV],DATESINPERIOD(DimDate[Date],MAX(DimDate[Date]),-30,DAY))
```

## Positive Review% 

```dax
Positive Review% = DIVIDE(
    CALCULATE(COUNTROWS('public bi_fact_sales'),'public bi_fact_sales'[review_score]>=3.5),
    CALCULATE(COUNTROWS('public bi_fact_sales'),NOT ISBLANK('public bi_fact_sales'[review_score]))
)
```

## Negative Review% 

```dax
Negative Review% = DIVIDE(
    CALCULATE(COUNTROWS('public bi_fact_sales'),'public bi_fact_sales'[review_score]<=2),
    CALCULATE(COUNTROWS('public bi_fact_sales'),NOT ISBLANK('public bi_fact_sales'[review_score]))
)
```

## Total Payment Value 

```dax
Total Payment Value = SUM('public bi_fact_sales'[payment_value])
```

## Avg Installments 

```dax
Avg Installments = AVERAGE('public bi_fact_sales'[payment_installments])
```

## Avg Delivery Days 

```dax
Avg Delivery Days = CALCULATE(AVERAGEX(VALUES('public bi_fact_sales'[order_id]),CALCULATE(MAX('public bi_fact_sales'[delivery_days]))),'public bi_fact_sales'[order_status]="delivered")
```

## Late% 

```dax
Late% = DIVIDE([Late Orders],[Delivered Orders])
```

## Avg Revenue Per Seller 

```dax
Avg Revenue Per Seller = DIVIDE([Estimated revenue],DISTINCTCOUNT('public bi_fact_sales'[seller_id]))
```

## Total Sellers 

```dax
Total Sellers = DISTINCTCOUNT('public bi_fact_sales'[seller_id])
```

## Avg Order Value 

```dax
Avg Order Value = DIVIDE([GMV],[Orders])
```

## GMV LM 

```dax
GMV LM = CALCULATE([GMV],DATEADD(DimDate[Date],-1,MONTH))
```

## GMV MOM% 

```dax
GMV MOM% = DIVIDE([GMV]-[GMV LM],[GMV LM])
```

## Avg Selling Price 

```dax
Avg Selling Price = DIVIDE([GMV],[items])
```

## Repeat Customers 

```dax
Repeat Customers = COUNTROWS(
    FILTER(VALUES('public bi_fact_sales'[customer_unique_id]),[Orders]>1))
```

## Repeat Customer% 

```dax
Repeat Customer% = DIVIDE([Repeat Customers],[Customers])
```

## Orders Per Customer 

```dax
Orders Per Customer = DIVIDE([Orders],[Customers])
```

## GMV Per Customer 

```dax
GMV Per Customer = DIVIDE([GMV],[Customers])
```

## Single Order Customers 

```dax
Single Order Customers = [Customers]-[Repeat Customers]
```

## Reviewed Orders 

```dax
Reviewed Orders = CALCULATE([Orders],NOT ISBLANK('public bi_fact_sales'[review_score]))
```

## Avg Review Score 

```dax
Avg Review Score = AVERAGEX(VALUES('public bi_fact_sales'[order_id]),CALCULATE(AVERAGE('public bi_fact_sales'[review_score])))
```

## GMV Per Seller 

```dax
GMV Per Seller = DIVIDE([GMV],[Total Sellers])
```

## Orders Per Seller 

```dax
Orders Per Seller = DIVIDE(SUMX(VALUES('public bi_fact_sales'[seller_id]),[Orders]),[Total Sellers])
```

## Customer States 

```dax
Customer States = DISTINCTCOUNT('public bi_fact_sales'[customer_state])
```

## Seller State 

```dax
Seller State = DISTINCTCOUNT('public bi_fact_sales'[customer_state])
```

## Reviews 

```dax
Reviews = SWITCH(
    TRUE(),
    ISBLANK('public bi_fact_sales'[review_score]),"No Review",
    'public bi_fact_sales'[review_score]>=3.5,"Positive(3.5-5)",
    'public bi_fact_sales'[review_score]>2 && 'public bi_fact_sales'[review_score]<3.5,"Neutral(2-3.5)",
    "Negative(1-2)"
)
```

## Installment Group 

```dax
Installment Group = VAR X='public bi_fact_sales'[payment_installments]
RETURN
SWITCH(
    TRUE(),
    ISBLANK(X),"Unknown",
    X<=0,"Unknown",
    X<=1,"Single Payment",
    X<=3,"2-3 Installments",
    X<=6,"4-6 Installments",
    X<=12,"7-12 Installments",
    "12+ Installments"
)
```

## Delivery Status 

```dax
Delivery Status = SWITCH(
    TRUE(),
    'public bi_fact_sales'[order_status] <> "delivered",
        "Not Delivered",
    ISBLANK('public bi_fact_sales'[is_late]),
        "Unknown",
    'public bi_fact_sales'[is_late] = 1,
        "Late",
    "On Time"
)
```

## Delivery Bucket 

```dax
Delivery Bucket = VAR X =
    'public bi_fact_sales'[delivery_days]
RETURN
SWITCH(
    TRUE(),
    ISBLANK(X), "Unknown",
    X < 0, "Invalid",
    X <= 3, "0-3 Days",
    X <= 7, "4-7 Days",
    X <= 14, "8-14 Days",
    X <= 21, "15-21 Days",
    X <= 30, "22-30 Days",
    "31+ Days"
)
```

## DimDate 

```dax
DimDate = ADDCOLUMNS(
    CALENDAR(MIN('public bi_fact_sales'[purchase_date]),MAX('public bi_fact_sales'[purchase_date])),
    "Year",Year([Date]),
    "Month No",MONTH([Date]),
    "Month",FORMAT([Date],"MMM"),
    "Year-Month",FORMAT([Date],"YYYY-MM"),
    "Quarter","Q" & FORMAT([Date],"Q"),
    "WeekDay No",WEEKDAY([Date],2),
    "WeekDay",FORMAT([Date],"DDD"),
    "Month Start",DATE(YEAR([Date]),MONTH([Date]),1))
```

