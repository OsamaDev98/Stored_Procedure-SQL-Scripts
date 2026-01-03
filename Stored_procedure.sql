
-- Define stored procedure
ALTER PROCEDURE GetCustomerSummary @Country NVARCHAR(50) = 'USA' AS
	BEGIN
		BEGIN TRY
			DECLARE @TotalCustomers INT, @AVGScore FLOAT;
			/*
			======================
			Prepare & Cleanup Data
			======================
			*/
			IF EXISTS(SELECT 1 FROM Sales.Customers WHERE Score IS NULL AND Country = @Country)
				BEGIN
					PRINT('Updating NULL Scores to 0.')
					UPDATE
						Sales.Customers
					SET
						Score = 0
					WHERE
						Country = @Country
				END

			ELSE
				BEGIN
					PRINT('No NULL Scores Found.')
				END
			/*
			===================
			Generating Reports
			===================
			*/
			-- Find the total number of customers and the average score.
			SELECT
				@TotalCustomers = COUNT(*),
				@AVGScore = AVG(Score)
			FROM
				Sales.Customers
			WHERE
				Country = @Country;

			PRINT 'Total Customers From ' + @Country + ': ' + CAST(@TotalCustomers AS NVARCHAR);
			PRINT 'Average Score From ' + @Country + ': ' + CAST(@AVGScore AS NVARCHAR);

			-- Find the total number of orders and total sales.
			SELECT
				COUNT(O.OrderID) TotalOrders,
				SUM(O.Sales) TotalSales,
				1/0
			FROM
				Sales.Orders O
			LEFT JOIN
				Sales.Customers C
			ON
				O.CustomerID = C.CustomerID
			WHERE
				C.Country = @Country;

		END TRY

		BEGIN CATCH
			PRINT('An error occured.');
			PRINT('Error message: ' + ERROR_MESSAGE());
			PRINT('Error Number: ' + CAST(ERROR_NUMBER() AS NVARCHAR));
			PRINT('Error Line: ' + CAST(ERROR_LINE() AS NVARCHAR));
			PRINT('Error Procedure: ' + CAST(ERROR_PROCEDURE() AS NVARCHAR));
		END CATCH
	END
GO

-- Execute the stored procedure
EXEC GetCustomerSummary @Country = 'Germany'
EXEC GetCustomerSummary
