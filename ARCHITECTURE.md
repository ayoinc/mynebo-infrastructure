# MyNebo Infrastructure Architecture

## 🏗️ Modular Design

```
┌─────────────────────────────────────────────────────────────┐
│                     MyNebo Platform                        │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌─────────────┐    ┌─────────────┐    ┌─────────────┐     │
│  │  Frontend   │    │   Backend   │    │  Database   │     │
│  │   Module    │    │   Module    │    │   Module    │     │
│  │             │    │             │    │             │     │
│  │ S3 + CDN    │◄──►│ Elastic BS  │◄──►│ RDS Postgres│     │
│  └─────────────┘    └─────────────┘    └─────────────┘     │
│                                                             │
│  ┌─────────────┐    ┌─────────────────────────────────┐     │
│  │  Storage    │    │        Networking               │     │
│  │   Module    │    │         Module                  │     │
│  │             │    │                                 │     │
│  │ S3 Deploy   │    │ VPC + Subnets + Security Groups │     │
│  └─────────────┘    └─────────────────────────────────┘     │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## 📦 Module Details

### 1. Networking Module
**Purpose**: Foundation networking infrastructure
- **Resources**: VPC, Subnets, IGW, Route Tables
- **Outputs**: VPC ID, Subnet IDs
- **Dependencies**: None (base layer)

### 2. Storage Module  
**Purpose**: S3 buckets for deployments
- **Resources**: S3 bucket with versioning
- **Outputs**: Bucket ID
- **Dependencies**: None

### 3. Database Module
**Purpose**: PostgreSQL database with security
- **Resources**: RDS, Security Groups, Subnet Groups
- **Outputs**: Endpoint, DB name, Username
- **Dependencies**: Networking

### 4. Backend Module
**Purpose**: API server on Elastic Beanstalk
- **Resources**: EB App, Environment, IAM roles
- **Outputs**: CNAME, Endpoint URL
- **Dependencies**: Networking, Storage, Database

### 5. Frontend Module
**Purpose**: Static website with global CDN
- **Resources**: S3, CloudFront, OAC
- **Outputs**: Bucket ID, CloudFront domain
- **Dependencies**: None

## 🔄 Data Flow

```
Internet ──► CloudFront ──► S3 (Frontend)
    │
    └──► Load Balancer ──► Elastic Beanstalk ──► RDS
```

## 🚀 Deployment Order

1. **Networking** - Creates VPC foundation
2. **Storage** - Creates deployment bucket  
3. **Database** - Creates RDS in private subnets
4. **Backend** - Deploys API with DB connection
5. **Frontend** - Creates CDN for static files

## 🔧 Module Reusability

Each module is:
- **Self-contained** - Has its own variables/outputs
- **Reusable** - Can be used in different environments
- **Testable** - Can be tested independently
- **Scalable** - Easy to modify and extend