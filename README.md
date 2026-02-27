# 🚀 YouTube Data Engineering Pipeline (AWS | Terraform | Streaming-Ready)

## 📌 Project Overview

This project implements a fully automated, serverless Data Engineering pipeline on AWS using Infrastructure as Code (Terraform).

The system ingests raw YouTube statistics data, processes it through Bronze → Silver → Gold layers, and prepares analytics-ready datasets.

The architecture is designed to support both batch and streaming ingestion using AWS Kinesis Data Streams.

---

## 🏗 Architecture

### Batch Flow

S3 Upload → EventBridge → Step Functions → Glue Jobs → S3 Bronze/Silver/Gold → SNS Alerts

### Streaming-Ready Architecture

Kinesis Data Streams → (Consumer Layer) → Bronze → Silver → Gold

---

## 🧱 Tech Stack

- AWS S3 (Data Lake Storage)
- AWS Glue (ETL & Crawlers)
- AWS Step Functions (Orchestration)
- AWS EventBridge (Event-driven automation)
- AWS SNS (Notifications)
- AWS CloudWatch (Monitoring & Alarms)
- AWS Budgets (Cost Guardrails)
- AWS Kinesis Data Streams (Streaming Architecture Defined)
- Terraform (Infrastructure as Code)

---

## 📂 Data Lake Design

### 🥉 Bronze Layer
Raw ingestion data (CSV / JSON)

### 🥈 Silver Layer
Cleaned, schema-aligned, partitioned Parquet

### 🥇 Gold Layer
Aggregated analytics-ready datasets

---

## 🔁 Orchestration

State Machine Flow:

BronzeCleaner  
→ RawStatsToSilver  
→ GoldJob  
→ NotifySuccess / NotifyFailure

---

## 📊 Monitoring & Reliability

- Glue failure alarms
- Step Function failure alarms
- Lambda error alarms
- DPU usage alerts
- Monthly budget guardrails

---

## 🌊 Streaming Architecture (Kinesis)

The project defines AWS Kinesis Data Streams via Terraform to enable real-time ingestion.

Due to AWS student account limitations, Kinesis deployment requires full AWS subscription.

However, full Infrastructure as Code configuration is implemented for production-ready deployment.

---

## 🛠 Infrastructure as Code

All resources are provisioned and managed using Terraform.

Key modules:
- S3 buckets
- IAM roles and policies
- Glue jobs
- Crawlers
- Step Functions
- EventBridge rules
- Monitoring
- Budget controls
- Kinesis stream definition

---

## 🎯 Key Engineering Concepts Demonstrated

- Data Lake architecture design
- ETL pipeline development
- Event-driven automation
- Orchestrated workflows
- Infrastructure as Code
- Cloud cost governance
- Streaming system design
- Monitoring and observability

---

## 📈 Resume Value

Designed and implemented a scalable, event-driven Data Engineering pipeline using AWS services and Terraform, with streaming-ready architecture using Kinesis Data Streams.

---

## 🔮 Future Enhancements

- Glue Streaming consumer
- Apache Iceberg integration
- CI/CD pipeline for Terraform
- Data Quality validation layer
- Enhanced shard scaling strategy
