"""CoverOps kit aws-idle-report: a weekly email of resources that cost money while doing nothing. Reads only.

Env: TOPIC_ARN, REGIONS (comma-separated), SNAPSHOT_DAYS (int).
"""
import datetime
import os

import boto3


def idle(volumes, addresses, snapshots, snapshot_days, now):
    """Lines for the email: unattached volumes, Elastic IPs with no association, snapshots older than N days."""
    old = now - datetime.timedelta(days=snapshot_days)
    out = []
    for v in volumes:
        if v["State"] == "available":
            out.append(f"volume {v['VolumeId']}: {v['Size']} GiB {v['VolumeType']}, not attached")
    for a in addresses:
        if "AssociationId" not in a:
            out.append(f"elastic IP {a.get('PublicIp', a.get('AllocationId'))}: not associated")
    for s in snapshots:
        if s["StartTime"] < old:
            out.append(f"snapshot {s['SnapshotId']}: {s['VolumeSize']} GiB, from {s['StartTime']:%Y-%m-%d}")
    return out


def handler(event, context):
    now = datetime.datetime.now(datetime.timezone.utc)
    days = int(os.environ["SNAPSHOT_DAYS"])
    sections, total = [], 0
    for region in [r for r in os.environ["REGIONS"].split(",") if r]:
        ec2 = boto3.client("ec2", region_name=region)
        vols = [v for p in ec2.get_paginator("describe_volumes").paginate(Filters=[{"Name": "status", "Values": ["available"]}]) for v in p["Volumes"]]
        addrs = ec2.describe_addresses()["Addresses"]
        snaps = [s for p in ec2.get_paginator("describe_snapshots").paginate(OwnerIds=["self"]) for s in p["Snapshots"]]
        lines = idle(vols, addrs, snaps, days, now)
        total += len(lines)
        if lines:
            sections.append(f"{region} ({len(lines)})\n" + "\n".join("  - " + l for l in lines))
    body = ("Idle resources this week. Nothing was changed; check each one before deleting it.\n\n" + "\n\n".join(sections)
            if sections else "No idle volumes, Elastic IPs or old snapshots this week.")
    boto3.client("sns").publish(TopicArn=os.environ["TOPIC_ARN"], Subject=f"Idle AWS resources: {total} found", Message=body)
    return {"found": total}
