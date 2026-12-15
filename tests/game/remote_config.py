"""Synthetic, in-process config for the isolated mobile tests. No hosted endpoints."""
import base64
import hashlib
import json
from pathlib import Path
import struct
import sys


def config():
    # Keep the workflow to a single offering step. The app-owned presenter in
    # Smoke.lua can complete it without creating a real paywall or starting a purchase.
    return {
        "ad_rewards": {"default": {"local-reward": {
            "reward": {"type": "virtual_currency", "code": "GOLD", "amount": 7},
            "more_rewards": [{"type": "entitlement", "identifier": "pro", "duration_in_seconds": 3600}]
        }}},
        "ui_config": {
            "app": {"fonts": {}, "colors": {}},
            "localizations": {},
            "custom_variables": {},
            "variable_config": {"variable_compatibility_map": {}, "function_compatibility_map": {}}
        },
        "audiences": {"default": {"everyone": {"id": "everyone", "rules": {"==": [1, 1]}}}},
        "checkpoint_rules": {
            "offline-noop": {"rules": []},
            "offline-shop": {"rules": [
                {"id": "shop-rule", "audience_id": "everyone", "workflow_id": "local-shop"}
            ]},
            "offline-unavailable": {"rules": [
                {"id": "bad-rule", "audience_id": "everyone", "workflow_id": "missing"}
            ]}
        },
        "workflows": {"local-shop": {
            "id": "local-shop", "initial_step_id": "one", "display_name": "Local test",
            "steps": {"one": {"id": "one", "type": "offering", "param_values": {
                "offering_identifier": "store"
            }}},
            "screens": {}
        }}
    }


def encode(document):
    return json.dumps(document, sort_keys=True, separators=(',', ':')).encode('utf-8')


def digest(data):
    return hashlib.sha256(data).digest()[:24]


def container():
    # The SDK requests application/x-rc-format. RC Container v1 has an 8-byte
    # header followed by aligned, uncompressed elements with a truncated hash.
    blobs = {}
    topics = {}
    for topic, entries in config().items():
        topics[topic] = {}
        for key, document in entries.items():
            body = encode(document)
            ref = base64.urlsafe_b64encode(digest(body)).decode('ascii')
            blobs[ref] = body
            topics[topic][key] = {"blob_ref": ref, "prefetch": True}
    header = encode({"domain": "app", "manifest": "offline", "active_topics": list(topics),
                     "prefetch_blobs": list(blobs), "topics": topics})
    result = bytearray(b'RC\x01' + bytes(5))
    for element in (header, *blobs.values()):
        result.extend(struct.pack('<24sII', digest(element), len(element), 0))
        result.extend(element)
        result.extend(bytes(-len(element) % 8))
    return bytes(result)


def encoded_config():
    return base64.b64encode(container()).decode('ascii')


if __name__ == '__main__':
    dest = Path(sys.argv[1])
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(encoded_config(), encoding='ascii')
