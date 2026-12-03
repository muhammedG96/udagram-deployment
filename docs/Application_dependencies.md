# Application dependencies

This document lists the runtime, tooling and library dependencies of Udagram. Exact versions are pinned in each package's `package.json`, so check those files for the full list.

## Runtime and tooling

| Dependency | Used for |
| --- | --- |
| Node.js 14.15 | Local development and the CircleCI build |
| Node.js 26 on Amazon Linux 2023 | Elastic Beanstalk platform that runs the API |
| npm | Package manager. Local development and CircleCI use the npm version that ships with Node 14 (6.x) |
| Ionic CLI 6 | Serves and builds the frontend (`ionic serve`, `ionic build`) |
| TypeScript 4 | Compiles the API (`tsc`) |
| AWS CLI 2 | Uploads the frontend to S3 and manages AWS resources |
| EB CLI | Creates and deploys the Elastic Beanstalk environment |
| Git and GitHub | Source control and the trigger for CircleCI |
| CircleCI | Runs the build and deploy pipeline |
| PostgreSQL client (`psql`) | Connects to the RDS database for checks |

## Frontend (`udagram/udagram-frontend`)

| Dependency | Used for |
| --- | --- |
| Angular | Application framework |
| Ionic (`@ionic/angular`) | Mobile-style UI components |
| RxJS | Reactive programming and HTTP streams |
| Angular CLI (`ng`) | Builds the app (`ng build`) and runs lint |
| Jasmine and Karma | Unit tests |

## API (`udagram/udagram-api`)

| Dependency | Used for |
| --- | --- |
| Express | Web server and routing |
| Sequelize and `sequelize-typescript` | ORM for PostgreSQL models (users, feed items) |
| `pg` | PostgreSQL driver |
| `jsonwebtoken` | Creates and verifies JWT tokens for login |
| `bcrypt` | Hashes passwords |
| `aws-sdk` | Creates signed URLs for S3 photo upload and download |
| `cors` | Allows the frontend origin to call the API |
| `body-parser` | Parses JSON request bodies |
| `dotenv` | Loads environment variables locally |

## Cloud services

| Service | Used for |
| --- | --- |
| Amazon S3 | Static website hosting for the frontend and storage for uploaded photos |
| AWS Elastic Beanstalk | Hosts the API |
| Amazon RDS (PostgreSQL) | Stores users and feed items |
| AWS IAM | Access key used by the CLI and by CircleCI |

## Environment variables

`POSTGRES_USERNAME`, `POSTGRES_PASSWORD`, `POSTGRES_HOST`, `POSTGRES_DB`, `AWS_BUCKET`, `AWS_REGION`, `AWS_PROFILE`, `JWT_SECRET`, `URL`

## Installing

```bash
# API
cd udagram/udagram-api && npm install .

# Frontend
cd udagram/udagram-frontend && npm install -f
```

The frontend install uses `-f` because of peer dependency conflicts in the older Ionic and Angular packages. Do not run `npm audit fix`, as it can break the pinned versions.
