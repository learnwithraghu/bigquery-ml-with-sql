# 08 — Clean up the demo resources

## Purpose

Remove the resources created for ShopSmart when you no longer need them. Cleanup helps avoid retaining demo tables, models, and a BigQuery connection.

## What the script deletes

`cleanup.sh` asks for confirmation, then removes the entire dataset configured by `PROJECT_ID` and `DATASET`, including its tables, views, and models. It also attempts to remove the configured BigQuery connection.

**This is destructive.** Before confirming, make sure the active configuration points to a dataset and connection dedicated to this demo. Do not use a shared connection or a dataset containing other work you need to keep.

## Run cleanup

From the `demo/` directory, with `00_setup/config.sh` sourced:

```bash
bash 08_cleanup/cleanup.sh
```

The script proceeds only when you enter lowercase `y`; any other response cancels the cleanup. Verify the project, dataset, and connection shown in the prompt before confirming.
