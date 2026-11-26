Assumptions



The scenario:-

I am the analyst for an online retailer. The VP of Merchandising says that sales keep growing but profit does not. My job was to find out whether that is true, and if so, which products, regions and discount levels are costing the company money.



Who this is for:-

The VP of Merchandising, who needs to decide where to change pricing and discount rules.



Where the data came from:-

The Sample Superstore dataset from Kaggle, uploaded by vivek468. I downloaded it in November 2026. It covers orders from January 2014 to December 2017.



Choices I made along the way:-

I treated this dataset as the complete sales history of the retailer.

I removed one order line that was an exact copy of another, ignoring the row number.

I kept every sale with negative profit. These are the main subject of the project, so deleting them would have hidden the problem.

I counted a discount above 30 percent as a heavy discount, and I grouped all discounts into four bands: none, up to 20 percent, 20 to 40 percent, and above 40 percent.

I calculated margin as total profit divided by total sales. I never averaged margins across rows, because that gives small products too much weight.

For the profit leak estimate, I compared heavily discounted sales with what they would have earned at the margin of lightly or undiscounted sales.



What I am not sure about:-

The data does not include shipping costs or returns, so I cannot say how much they affect profit.

The leak estimate assumes customers would still have bought at a normal price. Some would not have, so the real figure is probably lower than my upper estimate.

