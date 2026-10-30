import requests
import json

API_KEY = "<TRIPO_API_KEY .env dosyasinda>"
API_URL = "https://api.tripo.com/v1/assets"

def generate_assets(asset_manifest):
    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json"
    }
    response = requests.post(API_URL, headers=headers, data=json.dumps(asset_manifest))
    if response.status_code == 200:
        return response.json()
    else:
        print(f"Error: {response.status_code}")
        return None

if __name__ == "__main__":
    asset_manifest = {
        "assets": [
            {
                "name": "sword",
                "type": "model",
                "path": "res://assets/models/sword.tres"
            },
            {
                "name": "shield",
                "type": "model",
                "path": "res://assets/models/shield.tres"
            },
            {
                "name": "potion",
                "type": "item",
                "path": "res://assets/items/potion.tres"
            }
        ]
    }
    assets = generate_assets(asset_manifest)
    if assets:
        print("Assets generated successfully:", assets)
    else:
        print("Failed to generate assets.")
