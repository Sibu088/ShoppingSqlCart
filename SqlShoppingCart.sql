CREATE TABLE Products_Menu (
    Id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL
);

DROP TABLE IF EXISTS Products_Menu;

INSERT INTO Products_Menu (Id,name, price)
VALUES ('1','Coke', 10.00);

INSERT INTO Products_Menu (Id,name, price)
VALUES ('3','Coke', 5.00);


SELECT * FROM Products_Menu;

CREATE TABLE Cart (
    ProductId INT PRIMARY KEY,
    qty INT NOT NULL,
    FOREIGN KEY (ProductId) REFERENCES Products_Menu(Id)
);

DROP TABLE IF EXISTS Cart;


SELECT * FROM Cart;

CREATE TABLE Users (
    User_ID SERIAL PRIMARY KEY,
    username VARCHAR(100) NOT NULL
);

DROP TABLE IF EXISTS Users;

INSERT INTO Users (User_ID, Username)
VALUES (1, 'Arnold');

INSERT INTO Users(User_ID, Username)
VALUES (2,'Mark');

INSERT INTO Users (User_ID, Username)
VALUES (3,'Sibusiso');

SELECT * FROM Users;

CREATE TABLE OrderHeader (
    OrderID SERIAL PRIMARY KEY,
    UserID INT NOT NULL,
    OrderDate TIMESTAMP NOT NULL,
    FOREIGN KEY (UserID) REFERENCES Users(User_ID)
);


SELECT * FROM OrderHeader;

CREATE TABLE OrderDetails (
    OrderHeader INT NOT NULL,
    ProdID INT NOT NULL,
    qty INT NOT NULL,
    PRIMARY KEY (OrderHeader, ProdID),
    FOREIGN KEY (OrderHeader) REFERENCES OrderHeader(OrderID),
    FOREIGN KEY (ProdID) REFERENCES Products_Menu(Id)
);

SELECT * FROM OrderDetails;

-- Add Coke
INSERT INTO Cart (ProductId, qty)
VALUES (1, 1)
ON CONFLICT (ProductId) DO UPDATE
SET qty = Cart.qty + 1;


-- Add Chips
INSERT INTO Cart (ProductId, qty)
VALUES (2, 1)
ON CONFLICT (ProductId) DO UPDATE
SET qty = Cart.qty + 1;

-- Add Coke
INSERT INTO Cart (ProductId, qty)
VALUES (3,1)
ON CONFLICT (ProductId) DO UPDATE
SET qty = Cart.qty + 1;
SELECT * FROM Cart;

--Remove Items from Cart--
-- If qty > 1, decrement
UPDATE Cart
SET qty = qty - 1         -- decreases the quantity of that product by 1
WHERE ProductId = 1       -- only for the product with ID = 1 (in your case, Coke)
  AND qty > 1;            -- only if there’s more than 1 in the cart

UPDATE Cart
SET qty = qty -1
WHERE ProductId = 2
 AND qty > 1;

Update Cart 
SET qty =qty -1
Where ProductId = 3
 And qty > 1;

UPDATE Users
SET Username = 'Mark'
WHERE User_ID = 2;


-- If qty = 1, remove
-- Step 1: Remove the product from the cart entirely
-- This will only delete rows where:
--   - ProductId = 1  (in your case, "Coke")
--   - qty = 1  (meaning this is the last one in the cart)

-- Delete Coke from the cart if its quantity is exactly 1
DELETE FROM Cart
WHERE ProductId = 1  -- ProductId = 1 is Coke
  AND qty = 1;       -- Only delete if quantity is exactly 1

DELETE FROM Cart
WHERE ProductId = 2 --ProductId = 2 is Coke
 AND qty = 1; 

 DELETE FROM Cart
 WHERE ProductId = 3
 AND qty = 1;
-- Step 2: Show the current contents of the cart after deletion
-- This lets you verify that the product has been removed.
SELECT * FROM Cart;


-- Print all orders with details
SELECT oh.OrderID, u.username, p.name, p.price, od.qty
FROM OrderHeader oh
JOIN Users u ON oh.UserID = u.User_ID
JOIN OrderDetails od ON oh.OrderID = od.OrderHeader
JOIN Products_Menu p ON od.ProdID = p.Id;




-- This function adds a product to the Cart table.
-- If the product already exists in the cart, it increases its quantity by 1.
-- If the product does not exist in the cart, it inserts it with quantity = 1.

SELECT * FROM OrderDetails;
SELECT * FROM OrderHeader;

--Bonus--

CREATE OR REPLACE FUNCTION add_to_cart(pid INT)  -- pid = product ID to add
RETURNS VOID AS $$  -- No value is returned, just an action performed
BEGIN
    -- Try inserting the product into the Cart with qty = 1
    INSERT INTO Cart (ProductId, qty)
    VALUES (pid, 1)
    
    -- If the product already exists (conflict on ProductId),
    -- update its quantity by adding 1 to the existing qty.
    ON CONFLICT (ProductId) DO UPDATE
    SET qty = Cart.qty + 1;
END;
$$ LANGUAGE plpgsql;  -- Function is written in PostgreSQL's procedural language

-- This function removes one unit of a product from the Cart.
-- If the product quantity is greater than 1, it subtracts 1.
-- If the product quantity is exactly 1, it removes the product from the cart entirely.

CREATE OR REPLACE FUNCTION remove_from_cart(pid INT)  -- pid = product ID to remove
RETURNS VOID AS $$  -- No value is returned, only updates/deletes happen
BEGIN
    -- Step 1: Decrease the quantity by 1, but only if the current quantity is greater than 1.
    -- This ensures we don’t get zero or negative quantities in the table.
    UPDATE Cart
    SET qty = qty - 1
    WHERE ProductId = pid AND qty > 1;

    -- Step 2: If the quantity was 1, remove the product entirely from the cart.
    -- This cleans up the cart so it doesn't store products with qty = 0.
    DELETE FROM Cart
    WHERE ProductId = pid AND qty = 1;
END;
$$ LANGUAGE plpgsql;  -- Function is written in PostgreSQL's procedural language
