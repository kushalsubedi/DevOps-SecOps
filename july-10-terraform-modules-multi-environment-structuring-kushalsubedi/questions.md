#### Convert Infra to Modules:
- Create modules/ec2 and modules/s3 modules.
- Each module should:
  - Accept input variables (e.g., name, tags, region)
  - Return output (e.g., instance ID, bucket name)
#### Create Environment Configurations:
  - Build two environments: dev and prod.
  - Override different values in each (e.g., tags, AMI ID) using map variables.

 #### DRY Refactor:
- Use locals, map, and count or for_each to reduce duplication.
#### Deliverables:
- Working terraform plan output for both environments.
#### Bonus (Optional):
- Use a locals.tf file to centralize commonly reused values.


