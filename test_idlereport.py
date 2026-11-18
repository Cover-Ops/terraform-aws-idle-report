import datetime

from idlereport import idle

NOW = datetime.datetime(2026, 11, 18, tzinfo=datetime.timezone.utc)


def test_idle():
    lines = idle(
        [{"VolumeId": "vol-1", "State": "available", "Size": 8, "VolumeType": "gp3"}, {"VolumeId": "vol-2", "State": "in-use", "Size": 8, "VolumeType": "gp3"}],
        [{"PublicIp": "198.51.100.1"}, {"PublicIp": "198.51.100.2", "AssociationId": "eipassoc-1"}],
        [{"SnapshotId": "snap-old", "VolumeSize": 20, "StartTime": NOW - datetime.timedelta(days=200)},
         {"SnapshotId": "snap-new", "VolumeSize": 20, "StartTime": NOW - datetime.timedelta(days=3)}],
        90, NOW)
    assert lines == ["volume vol-1: 8 GiB gp3, not attached", "elastic IP 198.51.100.1: not associated", "snapshot snap-old: 20 GiB, from 2026-05-02"]


if __name__ == "__main__":
    test_idle(); print("ok")
