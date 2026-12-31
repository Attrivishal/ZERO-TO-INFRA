## AWS VPC (Virtual Private Cloud)

> Production-oriented Terraform implementation: see
> [11-production-vpc](../../11-production-vpc/README.md). The example in this
> document is conceptual and should not be treated as a complete production
> network implementation.

## 1. What is Amazon VPC?

  1.1 Definition

Amazon VPC (Virtual Private Cloud) is a networking service provided by AWS that allows you to create your own logically isolated virtual network within the AWS Cloud.

Inside this network, you can launch and manage AWS resources such as:

     1. EC2 instances
     2. RDS databases
     3. Load Balancers
     4. Other AWS networking and application services

A VPC gives you control over how your cloud resources are connected and how they communicate with each other.

  1.2 Understanding VPC in Simple Terms

    Think of a VPC as your own private network inside AWS.

    Just as an organization has its own office network where computers and servers communicate, a VPC provides a similar networking environment for cloud resources.

    You decide how your network is organized and how resources communicate.

  1.3 Simple Example:

      Suppose you are building an application on AWS.

      You create a VPC named application-vpc and launch two EC2 instances inside it.

      Both the instances belong to the same VPC and can communicate with each other when the required networking and security rules permit it.

               AWS CLOUD
                  |
                  |
          +------------------+
          |       VPC        |
          |                  |
          |  +------------+  |
          |  | EC2 - A    |  |
          |  +------------+  |
          |                  |
          |  +------------+  |
          |  | EC2 - B    |  |
          |  +------------+  |
          |                  |
          +------------------+

This is a basic example of resources running inside a VPC.

  1.4 Important Characteristic

    1. A VPC is logically isolated within AWS.

    2. A VPC belongs to a single AWS Region.

    3. It can span multiple Availability Zones within that Region.

    4. You can define its IP address range.

    5. You control its networking and security configuration.

    6. AWS provides a default VPC, and you can also create custom VPCs.

  1.5 VPC in Terraform

Terraform provides the aws_vpc resources to create and manage a VPC.

Basic Syntax:

    resource "aws_vpc" "main" {
      cidr_block = "10.0.0.0/16"

      tags = {
        Name = "application-vpc"
      }
    }

    We'll understand every argument and configuration later in the Terraform implementation section.

  1.6 Key Takeaways

       -> VPC stands for Virtual Private Cloud.

      -> It is an AWS networking service.

      -> It provides a logically isolated virtual network.

      -> AWS resources can be launched inside a VPC.

      -> It gives you control over cloud networking.

      -> Terraform uses aws_vpc to create a VPC.

## 2. Why Do We Need Amazon VPC?

    2.1 The Need for Network Isolation

    Let's Imagine a company hosting its application on AWS.

    The Application has:

       -> Web Servers
       -> Application Servers
       -> Databases
       -> Internal Services

    Basically these resources need to communicate with each other. However, they should not all be accessible to everyone.

    for example:

       - Customers Should access the application.
       - Application servers should communicates with databases.
       - Databases should not be directly accessible from the public internet.
       - Only authorized adminstrators should manage servers.

    We need a way to organize these resources and control their network communication.

    Amazon VPC provides this networking environment.


    2.2 Why do Organizations Use VPC?

      Organization can create separate VPCs for different workloads or environments.


      For example:

         1. Development VPC
         2. Testing VPC
         3. Production VPC

      This helps separate infrastructure and control communication between environments.

   2.3 IP Address Management

     So You know that Every network needs an IP address range to identify its resources.

     VPC allows you to define the IP address for your network

       Example:

           Application VPC
           10.0.0.0/16

    This gives network engineers control over private IP addressing and network planning.

  2.4 Network Security

    Organizations need to control which resources can communicate with each other.

    VPC networking supports security mechanisms such as:

          -> Security Group
          -> Network ACLs
          -> Route Tables

     This mechanisms help control network traffic and restrict unauthorized access.

  2.5 Public and Private Network Design

       Not every application component need direct internet connectivity. 

         For example: 
             
            -> A public-facing load balancer may need internet access.

            -> Application servers may need to remain private.

           -> Databases should generally remain inaccessible directly from the internet.

    VPC allows engineers to design separate network segments for these requirements.

 2.6 Controlled Network Connectivity
    
    Applicationrunning in AWS often need to communicate with different networks and services.
      
      Example
         - Public Internet
         - Other VPcs
         - On-premises data centers
         - Other AWS services
    
    VPC provides the networking foundation for configuring these connections through components such as Internet Gateways, NAT Gateways, VPC Peering, VPN connections, and VPC Endpoints.

    We will study these components separately as we progress through AWS networking. 

  2.7 Scalable Application Architecture

  As applications grow, organizations may need:

     - Additional application servers.
     - More databse resources.
     - Multiple Availability Zones.
     - Separate application environments.
     - Communication between internal services.

     VPC  provides the networking foundation for organizing these resources and controlling their communication. 

  
  ## Real world Industry Scenario 

     Consider an E-commerce company hosting its application on AWS.

     The company needs to provide online shopping services to customers while protecting sensitive information stored in its database.

     Its application contains three main tiers:

       1: Web tier: Handles incoming customers requests.
       2: Application tier: Processes business logic and application operations.
       3: Databases Tier: Stores customer information, orders, and application data. 

    A typical network architecture looks like this:

         

                  INTERNET USERS
                          |
                          v
                +-------------------+
                | Internet Gateway  |
                +-------------------+
                          |
                          v
+------------------------------------------------+
|                  AWS VPC                       |
|                10.0.0.0/16                     |
|                                                |
|  PUBLIC SUBNET                                 |
|  10.0.1.0/24                                   |
|  +------------------------------------------+  |
|  | Application Load Balancer                |  |
|  +------------------------------------------+  |
|                       |                        |
|                       v                        |
|  PRIVATE APPLICATION SUBNET                    |
|  10.0.2.0/24                                   |
|  +----------------+    +----------------+      |
|  | EC2 Instance 1 |    | EC2 Instance 2 |      |
|  +----------------+    +----------------+      |
|                       |                        |
|                       v                        |
|  PRIVATE DATABASE SUBNET                       |
|  10.0.3.0/24                                   |
|  +------------------------------------------+  |
|  | RDS Database                             |  |
|  +------------------------------------------+  |
|                                                |
+------------------------------------------------+

How this architecture works?
  
  - Customer access the application through internet.
  - The Internet Gateway provides the internet connectivity required by the internet facing load balancer.
  - The Application load  balancer distributes incoming requests across healthy application servers.
  - EC2 instances process application requests.
  - Application servers communicate with the RDS database through private network connectivity. 
  - RDS database is isolated and not directly accessible from the internet.

  ## Why this architecture used in industry? 
    
    - The database is not directly exposed to the public internet.
    - Application servers can scale indepently.
    - Network access can be restricted between application tiers.
    - Multiple Avaliability zones cab be used for higher availability. 
    - Infrastructure can be managed consistenly using Terraform.

    NOTE:  This is a conceptual architecture. A production implementation also requires correctly configured route tables, security groups, network ACLs, databases subnet groups, and other networking components.
     
   
   2.8 Default VPC vs Custom VPC
     
     AWS  provides  a Default VPC in supported Regions. 

     You can launch AWS resources inside the Default VPC without creating a custom VPC

     However, organizations ofter create custom VPCs when they need greater control over their network architecture. 

     

    


    