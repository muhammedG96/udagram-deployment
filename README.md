# Udagram

Udagram is a simple photo-sharing app. Users register, log in, post photos with a caption and browse a feed. This repository contains the Ionic/Angular frontend, the Node.js/Express API and the CI/CD pipeline that deploys both to AWS.

**Live app:** http://udagram-frontend-mg-48271936.s3-website.eu-north-1.amazonaws.com

**API:** http://udagram-api-dev.eba-g6f2czzs.eu-north-1.elasticbeanstalk.com/api/v0/feed

![Udagram running on AWS](docs/screenshots/app.png)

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
package.json                Root scripts used by the pipeline
udagram/
  udagram-api/              Express API (TypeScript)
  udagram-frontend/         Ionic/Angular app
  set_env.sh                Local environment variables (not committed)
docs/                       Infrastructure, pipeline and dependency documentation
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

Note: both frontend environment files currently point to the deployed API. To develop against a local API, set `apiHost` in `src/environments/environment.ts` to `http://localhost:8080/api/v0`.

## Deployment

Every push to `main` runs the CircleCI pipeline: `build` runs automatically, `hold` waits for a manual approval, and `deploy` ships the API to Elastic Beanstalk and the frontend to S3. See [docs/Pipeline_description.md](docs/Pipeline_description.md).

## Documentation

- [Infrastructure description](docs/Infrastructure_description.md)
- [Pipeline description](docs/Pipeline_description.md)
- [Application dependencies](docs/Application_dependencies.md)

## Configuration

The API reads these environment variables. They are set in `set_env.sh` locally, in the Elastic Beanstalk environment properties in production and in the CircleCI project settings for the pipeline. No secrets are stored in the repository.

`POSTGRES_USERNAME`, `POSTGRES_PASSWORD`, `POSTGRES_HOST`, `POSTGRES_DB`, `AWS_BUCKET`, `AWS_REGION`, `AWS_PROFILE`, `JWT_SECRET`, `URL`
