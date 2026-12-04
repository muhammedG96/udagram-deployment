# Infrastructure description

Udagram runs on three AWS services in the `eu-north-1` (Stockholm) region: Amazon S3 for the frontend, AWS Elastic Beanstalk for the API and Amazon RDS for the database. The same S3 bucket also stores the photos users upload.

## Architecture diagram

![Udagram AWS architecture](diagrams/architecture.png)

<details>
<summary>Architecture diagram as Mermaid (rendered by GitHub, editable source)</summary>

```mermaid
flowchart LR
    User([User's browser])
    subgraph AWS["AWS eu-north-1"]
        S3["S3 bucket<br/>static website hosting (Ionic/Angular frontend)<br/>and uploaded photos"]
        EB["Elastic Beanstalk<br/>udagram-api-dev<br/>(Node.js / Express API)"]
        RDS[("RDS PostgreSQL<br/>users and feed items")]
    end

    User -- "1. loads the app (HTTP)" --> S3
    User -- "2. API calls /api/v0/*" --> EB
    EB -- "3. SQL queries (port 5432)" --> RDS
    EB -- "4. signs upload and download URLs" --> S3
    User -- "5. uploads and loads photos with signed URLs" --> S3
```

The same source is in [diagrams/architecture.mmd](diagrams/architecture.mmd).

</details>

## Services

### Amazon S3: frontend hosting

- Bucket `udagram-frontend-mg-48271936` has **static website hosting** enabled with `index.html` as index and error document.
- The built Ionic/Angular app (`www/`) is uploaded to the bucket with public-read access by `bin/deploy.sh`, which reads the bucket name and region from the `AWS_BUCKET` and `AWS_REGION` variables.
- A bucket policy allows public reads, and a CORS rule allows the browser to talk to the bucket.
- Website endpoint: `http://udagram-frontend-mg-48271936.s3-website.eu-north-1.amazonaws.com`. S3 website endpoints serve HTTP only.
- The same bucket also holds the photos users post. The API signs upload and download URLs, so the browser sends images straight to S3 and the API never handles the file itself.

### AWS Elastic Beanstalk: API

- Application `udagram-api`, environment `udagram-api-dev`, single-instance (no load balancer), Node.js platform on Amazon Linux 2023.
- Runs the compiled Express API (`server.js`). The deployment artifact is `www/Archive.zip`, built from the TypeScript sources.
- Exposes the REST API under `/api/v0` (users, authentication, feed).
- Configuration is passed as environment properties: database connection values, `AWS_BUCKET`, `AWS_REGION`, `AWS_PROFILE`, `JWT_SECRET` and `URL` (the frontend address, which the API only prints at startup). The pipeline sets them with `eb setenv` from the CircleCI project variables on every deploy.
- URL: `http://udagram-api-dev.eba-g6f2czzs.eu-north-1.elasticbeanstalk.com`

### Amazon RDS: database

- PostgreSQL instance (free-tier template) in the default VPC with public access enabled.
- Stores users and feed items. Sequelize creates and queries the tables.
- A security group inbound rule allows PostgreSQL (port 5432) so the API and the developer's machine can connect.

## How the parts connect

1. The browser downloads the frontend from the S3 website.
2. The frontend calls the Elastic Beanstalk API. The API address is set as `apiHost` in `src/environments/environment.ts` and `environment.prod.ts`.
3. The API reads and writes users and feed items in RDS.
4. To post a photo, the frontend asks the API for a signed S3 URL, then uploads the image straight to the bucket.
5. The feed returns photo URLs that the browser loads from S3.

## Security notes

- The database is publicly reachable and its security group is open to all IPv4 addresses. This is acceptable only for a short-lived course project, so the database should be deleted when the project is finished.
- Secrets (database password, JWT secret, AWS keys) are kept out of the repository. They are stored as CircleCI project variables, and the pipeline sends them to the Elastic Beanstalk environment properties with `eb setenv`.
- The API accepts requests from any origin (`origin: '*'` in `server.ts`), so `URL` does not restrict who can call it.
- The Elastic Beanstalk environment serves HTTP only, so the frontend must also be opened over HTTP to avoid mixed-content blocking.
