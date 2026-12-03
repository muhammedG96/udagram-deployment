# Application dependencies

This document lists the runtime, tooling and library dependencies of Udagram. Versions are the ranges declared in each package's `package.json`; the `package-lock.json` files pin the exact installed versions.

## Runtime and tooling

| Dependency | Version | Used for |
| --- | --- | --- |
| Node.js | 14.15 | Local development and the CircleCI build (the API `engines` field is 14.15.0) |
| Node.js on Amazon Linux 2023 | 26 | Elastic Beanstalk platform that runs the API |
| npm | 6.x | Package manager that ships with Node 14, used locally and in CircleCI |
| Ionic CLI | 6 | Serves and builds the frontend (`ionic serve`, `ionic build`) |
| TypeScript | ^4.2.3 (API), 3.5.3 (frontend) | Compiles the API (`tsc`) and the frontend |
| AWS CLI | 2 | Uploads the frontend to S3 and manages AWS resources |
| EB CLI | | Creates and deploys the Elastic Beanstalk environment |
| Git and GitHub | | Source control and the trigger for CircleCI |
| CircleCI | | Runs the build and deploy pipeline |
| PostgreSQL (Amazon RDS) | <!-- TODO: put the exact engine version from the RDS console, Configuration tab --> | Database engine |
| PostgreSQL client (`psql`) | | Connects to the RDS database for checks |

## Frontend (`udagram/udagram-frontend`)

| Dependency | Version | Used for |
| --- | --- | --- |
| Angular (`@angular/core`, `common`, `forms`, `router`, ...) | ^8.2.14 | Application framework |
| Ionic (`@ionic/angular`) | ^4.1.0 | Mobile-style UI components |
| Ionic Native (`core`, `splash-screen`, `status-bar`) | ^5.0.0 | Device plugin wrappers |
| RxJS | ~6.5.4 | Reactive programming and HTTP streams |
| zone.js | ~0.9.1 | Angular change detection |
| Angular CLI (`@angular/cli`) | ~8.3.25 | Builds the app (`ng build`) and runs lint |
| Karma | ~3.1.4 | Unit test runner |
| Jasmine (`jasmine-core`) | ~2.99.1 | Unit test framework |
| Protractor | ~5.4.0 | End-to-end tests |

## API (`udagram/udagram-api`)

| Dependency | Version | Used for |
| --- | --- | --- |
| Express | ^4.16.4 | Web server and routing |
| Sequelize | ^6.26.0 | ORM for PostgreSQL models (users, feed items) |
| `sequelize-typescript` | ^2.1.5 | TypeScript decorators for the Sequelize models |
| `pg` | 8.7.3 | PostgreSQL driver |
| `jsonwebtoken` | ^8.5.1 | Creates and verifies JWT tokens for login |
| `bcryptjs` | 2.4.3 | Hashes passwords (pure JavaScript, no native build step) |
| `aws-sdk` | ^2.429.0 | Creates signed URLs for S3 photo upload and download |
| `cors` | ^2.8.5 | Allows the frontend to call the API from the browser |
| `body-parser` | ^1.18.3 | Parses JSON request bodies |
| `dotenv` | ^8.2.0 | Loads environment variables from a local `.env` file |
| `email-validator` | ^2.0.4 | Validates email addresses at registration |
| `reflect-metadata` | ^0.1.13 | Required by the Sequelize decorators |
| `ts-node-dev` (dev dependency) | ^1.0.0-pre.32 | Runs the API in development mode (`npm run dev`) |

## Cloud services

| Service | Used for |
| --- | --- |
| Amazon S3 | Static website hosting for the frontend and storage for uploaded photos |
| AWS Elastic Beanstalk | Hosts the API |
| Amazon RDS (PostgreSQL) | Stores users and feed items |
| AWS IAM | Access key used by the CLI and by CircleCI |

## Environment variables

`POSTGRES_USERNAME`, `POSTGRES_PASSWORD`, `POSTGRES_HOST`, `POSTGRES_DB`, `AWS_BUCKET`, `AWS_REGION`, `AWS_PROFILE`, `JWT_SECRET`, `URL`

The API reads them in `udagram-api/src/config/config.ts`. Locally they come from `set_env.sh` (not committed), on Elastic Beanstalk from the environment properties and in the pipeline from the CircleCI project variables. `bin/deploy.sh` also uses `AWS_BUCKET` and `AWS_REGION`.

## Installing

```bash
# API
cd udagram/udagram-api && npm install .

# Frontend
cd udagram/udagram-frontend && npm install -f
```

The frontend install uses `-f` because of peer dependency conflicts in the older Ionic and Angular packages. Do not run `npm audit fix`, as it can break the pinned versions.
