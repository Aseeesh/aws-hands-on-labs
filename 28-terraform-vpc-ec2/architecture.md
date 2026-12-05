# Architecture

```mermaid
flowchart LR
  tf["Terraform<br/>(local state)"] -. creates and checks .-> vpc
  you["Your computer<br/>(one public IP)"] -->|HTTP 80| igw[Internet gateway]
  subgraph vpc["lab-28-vpc 10.28.0.0/16"]
    igw --> sg{{"lab-28-web-sg<br/>port 80 from one IP"}}
    subgraph subnet["lab-28-subnet 10.28.1.0/24"]
      sg --> web["t3.micro web server"]
    end
  end
```

The public route table sends internet traffic through the internet gateway.
