# Udagram

[![CircleCI](https://dl.circleci.com/status-badge/img/gh/muhammedG96/udagram-deployment/tree/main.svg?style=svg)](https://dl.circleci.com/status-badge/redirect/gh/muhammedG96/udagram-deployment/tree/main)

Udagram is a simple photo-sharing app. Users register, log in, post photos with a caption and browse a feed. This repository contains the Ionic/Angular frontend, the Node.js/Express API and the CI/CD pipeline that deploys both to AWS.

**Live app:** http://udagram-frontend-mg-48271936.s3-website.eu-north-1.amazonaws.com

**API:** http://udagram-api-dev.eba-g6f2czzs.eu-north-1.elasticbeanstalk.com/api/v0/feed

![Udagram running on AWS](screenshots/app.png)

## Overview

| Part | Technology | Hosted on |
| --- | --- | --- |
| Frontend | Ionic, Angular | Amazon S3 (static website hosting) |
| API | Node.js, Express, TypeScript, Sequelize | AWS Elastic Beanstalk |
| Database | PostgreSQL | Amazon RDS |
| Pipeline | CircleCI | CircleCI cloud, deploys to AWS |

All AWS resources are in the `eu-north-1` (Stockholm) region.

## Repository layout

```
.circleci/config.yml        CircleCI pipeline
package.json                Root scripts used by the pipeline (build, test, deploy)
udagram/
  udagram-api/              Express API (TypeScript)
  udagram-frontend/         Ionic/Angular app
  set_env.sh                Local environment variables (not committed)
docs/                       Infrastructure, pipeline and dependency documentation, plus diagrams
screenshots/                AWS console and CircleCI screenshots
```

## Run locally

1. Use Node 14 and install the Ionic CLI 6 (`npm install -g @ionic/cli@6`).
2. Fill in `udagram/set_env.sh` with your database, bucket and JWT values, then run `source set_env.sh`.
3. Start the API:
   ```bash
   cd udagram/udagram-api
   npm install .
   npx tsc
   npm run dev
   ```
4. Start the frontend in a second terminal:
   ```bash
   cd udagram/udagram-frontend
   npm install -f
   ionic serve
   ```
5. Open http://localhost:8100.

The frontend reads the API address from `src/environments/environment.ts` (development, `http://localhost:8080/api/v0`) and `src/environments/environment.prod.ts` (production, the Elastic Beanstalk API). The production build (`ng build --configuration production`) swaps the second file in.

## Deployment

`build` runs automatically on every push. On the `main` branch, `hold` then waits for a manual approval in CircleCI, and `deploy` sends the secrets from CircleCI to Elastic Beanstalk (`eb setenv`), ships the API there, and uploads the frontend to S3. See [docs/Pipeline_description.md](docs/Pipeline_description.md).

Useful root scripts: `npm run build`, `npm run test`, `npm run deploy`.

## Screenshots

- CircleCI: [successful `build`, `hold` and `deploy` run](screenshots/circleci.png)
- CircleCI: [project environment variables](screenshots/circleci-env-vars.png)
- AWS RDS: [database overview](screenshots/RDS%20database%20overview.png)
- AWS Elastic Beanstalk: [API environment](screenshots/Elastic%20Beanstalk%20API%20environment.png)
- AWS S3: [bucket overview](screenshots/s3%20bucket%20overview.png) and [static website hosting](screenshots/S3%20static%20website%20hosting.png)

## Documentation

- [Infrastructure description](docs/Infrastructure_description.md)
- [Pipeline description](docs/Pipeline_description.md)
- [Application dependencies](docs/Application_dependencies.md)
- Diagrams: [architecture](docs/diagrams/architecture.png) and [pipeline](docs/diagrams/pipeline.png)

## Configuration

The API reads these environment variables. They are set in `set_env.sh` locally, in the CircleCI project settings for the pipeline, and in the Elastic Beanstalk environment properties in production, which the pipeline sets from the CircleCI variables with `eb setenv`. No secrets are stored in the repository. `bin/deploy.sh` also uses `AWS_BUCKET` and `AWS_REGION`, and `URL` is only printed by the API at startup (CORS allows all origins).

`POSTGRES_USERNAME`, `POSTGRES_PASSWORD`, `POSTGRES_HOST`, `POSTGRES_DB`, `AWS_BUCKET`, `AWS_REGION`, `AWS_PROFILE`, `JWT_SECRET`, `URL`
