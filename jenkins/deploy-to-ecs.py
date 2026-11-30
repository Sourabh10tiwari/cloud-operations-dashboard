import json
import os
import sys

with open("task-definition.json", "r") as file:
    task_definition = json.load(file)

# Fields accepted by register-task-definition
allowed_fields = {
    "family",
    "taskRoleArn",
    "executionRoleArn",
    "networkMode",
    "containerDefinitions",
    "volumes",
    "placementConstraints",
    "requiresCompatibilities",
    "runtimePlatform",
    "cpu",
    "memory"
}

new_task_definition = {
    key: value
    for key, value in task_definition.items()
    if key in allowed_fields
}

# Build the image URI from Jenkins environment variables
new_image = (
    f'{os.environ["ECR_REGISTRY"]}/'
    f'{os.environ["ECR_REPOSITORY"]}:'
    f'jenkins-{os.environ["BUILD_NUMBER"]}'
)

# Update only the intended container image
for container in new_task_definition["containerDefinitions"]:
    if container["name"] == os.environ["ECS_CONTAINER_NAME"]:
        container["image"] = new_image
        break
else:
    sys.exit("ERROR: Expected ECS container was not found.")

# Save the new task definition
with open("new-task-definition.json", "w") as file:
    json.dump(new_task_definition, file, indent=2)

print("Prepared new ECS task definition.")
print(f"Container image: {new_image}")
print(f"Task family: {new_task_definition['family']}")