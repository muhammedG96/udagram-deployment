
## Environment variables

The API reads all settings from environment variables through `config.ts`. Nothing environment-specific is hard-coded.

`POSTGRES_HOST`: your Postgres host (the RDS endpoint)  
`POSTGRES_USERNAME`: your Postgres username  
`POSTGRES_DB`: your Postgres database name  
`POSTGRES_PASSWORD`: your Postgres password  
`AWS_REGION`: region of the S3 bucket, e.g. `eu-north-1`  
`AWS_PROFILE`: AWS CLI profile used locally, by default `default`  
`AWS_BUCKET`: the plain bucket name (not an ARN) used for uploaded photos  
`URL`: the frontend URL (the API only prints it at startup; CORS allows all origins)  
`JWT_SECRET`: secret used to sign JWT tokens, any long random string  

AWS credentials (`AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY`) are also needed. Locally they come from the AWS CLI profile. The API listens on port 8080.
