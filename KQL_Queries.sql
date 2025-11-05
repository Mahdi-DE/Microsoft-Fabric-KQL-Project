.create table RawData (price:string,bedrooms:int,bathrooms:int,airconditioning:string,parking:string,furnishingstatus:string) with (folder="Bronze")




 .create-or-alter function TransformRawData() {
RawData
| extend Capacity = bedrooms + bathrooms
| extend Capacity = toint(Capacity)
 }

.create table TransformedData (price:string,bedrooms:int,bathrooms:int,airconditioning:string,parking:string,furnishingstatus:string,Capacity:int) with (folder="Silver")

// IsEnabled (bool) - States if update policy is true - enabled, or false - disabled
// source (string) - Name of the table that triggers invocation of the update policy
// Query (string) - A query used to produce data for the update
// IsTransactional (bool) - States if the update policy is transactional or not, default is false). If transactional and the update policy fails, the source table is not updated.
// PropagateIngestionProperties (bool) - States if properties specified during ingestion to the source table, such as extent tags and creation time, apply to the target table
// read more - https://aka.ms/updatepolicy

.alter table TransformedData policy update
```[{
    "IsEnabled": true,
    "Source": "RawData",
    "Query": "TransformRawData()",
    "IsTransactional": false,
    "PropagateIngestionProperties": false
}]```


RawData
| take 55

TransformedData
| take 20


.create-or-alter materialized-view with (folder="Gold") FurnishingCapacity on table TransformedData
{
    TransformedData
    | summarize MaxCapacity = max(Capacity) by furnishingstatus
}

FurnishingCapacity
| sort by furnishingstatus
| render columnchart with (ycolumns=MaxCapacity, xcolumn=furnishingstatus)


SELECT *
FROM FurnishingCapacity

