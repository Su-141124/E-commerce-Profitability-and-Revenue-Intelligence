Data dictionary



The cleaned table is called orders. It has 9,993 rows and 24 columns. Each row is one product on one order.



Columns from the original file:-



row\_id: a number that identifies each row

order\_id: the code of the order the item belongs to

order\_date: the day the order was placed

ship\_date: the day the order was shipped

ship\_mode: how the order was shipped, such as Standard Class or Second Class

customer\_id: the code of the customer

customer\_name: the name of the customer

segment: the type of customer, which is Consumer, Corporate or Home Office

country: always United States in this data

city: the city the order was sent to

state: the state the order was sent to

postal\_code: the postal code of the delivery address

region: West, East, Central or South

product\_id: the code of the product

category: Furniture, Office Supplies or Technology

sub\_category: a more detailed type within the category, such as Tables or Phones

product\_name: the full name of the product

sales: the amount the customer paid for the line, in dollars

quantity: how many units were bought

discount: the share taken off the list price, from 0 up to 0.8

profit: what the store kept after costs, in dollars. A negative value means a loss



Columns I added during cleaning



discount\_band: the discount grouped as a label, either a. No discount, b. Up to 20%, c. 20 to 40%, or d. Above 40%

order\_month: the year and month of the order, for example 2016-11

order\_year: the year of the order



Things to remember when using this data

Margin is profit divided by sales. It is not stored as a column, and I calculate it in SQL and in Power BI.

Dates were originally stored as month, day and year, and I converted them to proper dates.

