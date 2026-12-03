#!/bin/bash
aws s3 cp --recursive --acl public-read --region eu-north-1 ./www s3://udagram-frontend-mg-48271936/
