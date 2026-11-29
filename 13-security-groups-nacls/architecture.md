# Architecture

```mermaid
flowchart LR
  you["Your computer<br/>(one public IP)"] -->|HTTP 80| igw[Internet gateway]
  subgraph vpc["lab-13-vpc 10.13.0.0/16"]
    igw --> nacl{{"NACL<br/>subnet boundary, stateless"}}
    subgraph subnet["lab-13-subnet 10.13.1.0/24"]
      sg{{"Security group<br/>server interface, stateful"}} --> web["t3.micro<br/>web server"]
    end
    nacl --> sg
  end
```

Replies take the same path back. The NACL checks them against its **outbound** rules. The security group lets them through because it allowed the request.
