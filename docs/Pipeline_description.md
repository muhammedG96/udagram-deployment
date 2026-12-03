# Pipeline description

The pipeline is defined in `.circleci/config.yml` and runs on CircleCI. It starts on every push to the `main` branch, builds and checks the code, waits for a manual approval and then deploys to AWS.

## Pipeline diagram

```mermaid
flowchart LR
    Dev([Developer]) -- "git push to main" --> GH[GitHub]
    GH -- "webhook" --> Build

    subgraph CircleCI
        Build["build<br/>install, lint, compile"]
        Hold{{"hold<br/>manual approval"}}
        Deploy["deploy<br/>build API, deploy API and frontend"]
        Build --> Hold --> Deploy
    end

    Deploy -- "eb deploy" --> EB["Elastic Beanstalk<br/>udagram-api-dev"]
    Deploy -- "aws s3 cp" --> S3["S3 bucket<br/>frontend"]
```

## Jobs

### `build` (automatic)

Runs in the `cimg/node:14.15` image with Node 14.15.

| Step | What it does |
| --- | --- |
| `node/install` and `checkout` | Installs Node 14.15 and fetches the repository |
| Install Front-End Dependencies | `npm run frontend:install`, installs the Ionic/Angular packages and prints the Node and npm versions |
| Install API Dependencies | `npm run api:install`, installs the Express API packages |
| Front-End Lint | `npm run frontend:lint`, runs the Angular linter |
| Front-End Build | `npm run frontend:build`, compiles the frontend into `www/` |
| API Build | `npm run api:build`, compiles the TypeScript API and creates `www/Archive.zip` for Elastic Beanstalk |

If any step fails, the pipeline stops and nothing is deployed.

### `hold` (manual approval)

An approval job that requires `build` to pass and only runs on the `main` branch. The pipeline pauses here until someone clicks **Approve** in CircleCI. This prevents an unreviewed commit from reaching production.

### `deploy` (after approval)

Runs in the `cimg/base:stable` image.

| Step | What it does |
| --- | --- |
| `node/install` | Installs Node 14.15 |
| `eb/setup` | Installs the Elastic Beanstalk CLI |
| `aws-cli/setup` | Installs and configures the AWS CLI from the project's AWS variables |
| `checkout` | Fetches the repository, including `.elasticbeanstalk/config.yml` |
| Install Dependencies | Installs frontend and API packages |
| Build API | `npm run api:build`, recreates `Archive.zip` because this job starts in a clean container |
| Deploy App | `npm run deploy`, deploys the API with `eb deploy` to `udagram-api-dev` and builds and uploads the frontend to the S3 bucket |

## Configuration

The pipeline uses these CircleCI project variables (Project Settings, Environment Variables). No secrets are stored in the repository.

- AWS access: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_DEFAULT_REGION` (`eu-north-1`)
- Application: `POSTGRES_USERNAME`, `POSTGRES_PASSWORD`, `POSTGRES_HOST`, `POSTGRES_DB`, `AWS_BUCKET`, `AWS_REGION`, `AWS_PROFILE`, `JWT_SECRET`, `URL`

## Orbs used

- `circleci/node@5.0.2`: installs Node.js
- `circleci/aws-elastic-beanstalk@2.0.1`: installs the EB CLI
- `circleci/aws-cli@3.1.1`: installs and configures the AWS CLI

## Result

After the `deploy` job succeeds, the new API version is live on Elastic Beanstalk and the new frontend build is live on the S3 website. Screenshots of a successful run (`build`, `hold`, `deploy`) are included in the submission.
