#!/bin/bash
# Uploads the built frontend (./www) to S3.
# AWS_BUCKET (plain bucket name) and AWS_REGION come from set_env.sh locally and from CircleCI project variables in the pipeline.
aws s3 cp --recursive --acl public-read --region "$AWS_REGION" ./www "s3://$AWS_BUCKET/"
