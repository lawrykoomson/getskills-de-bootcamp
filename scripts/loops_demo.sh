#!/bin/bash
# loops_demo.sh

# Create some test CSV files first
touch ~/de-pipeline/raw/customers.csv
touch ~/de-pipeline/raw/orders.csv
touch ~/de-pipeline/raw/products.csv

echo "--- FOR LOOP: Processing all CSV files ---"
for file in ~/de-pipeline/raw/*.csv; do
    filename=$(basename "$file")
    echo "Processing: $filename"
done

echo ""
echo "--- WHILE LOOP: Retry simulation ---"
attempt=1
while [ $attempt -le 3 ]; do
    echo "Connection attempt $attempt of 3..."
    attempt=$((attempt + 1))
done
echo "Done retrying"
