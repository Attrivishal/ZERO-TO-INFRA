## Let's start with the new topic :)

EFS = ELASTIC FILE SYSTEM

The name of the new topic is "AWS EFS file System". We are going to deep dive in this topic and understand about this topic in simplest way with the help of some example and analogy.

I request you to please stay focused throughout the way.

This section explain the engineering problems EFS solves. When to choose it over EBS, and the trade-offs you need to understand as a cloud/Devops Engineer.

## 1. Why do we need Amazon EFS?

So the core problem is:

     "How can multiple instance access the same files without maintaining separate copies of the data on each instance?"

Let me explain this with a simple scenario.

So, The scenario is:

     Imagine you have a web application running on 3 EC2 instance:

        EC2 instance 1 -> Has file: /data/images/photo.png
        EC2 instance 2 -> Has file: /data/images/photo.png
        EC2 instance 3 -> Has file: /data/images/photo.png

    The problem is: -

      - Each instance has its OWN COPY of the file.
      - If you update the photo on instance 1, you must        manually update it on instance 3 and instance 3
      - This is messy, error-prone and very Time-consuming

    Now you are thinking that why this happens?

        EBS Volume are attached to ONE EC2 instance at a time (in most cases). They cannot be shared accross multiple instances.

       Like this:

        EC2 Instance 1 -> EBS Volume 1 (its own storage)
        EC2 Instance 2 -> EBS Volume 2 (its own storage)
        EC2 Instance 3 -> EBS Volume 3 (its own storage)

     Each Instance has its own separate storage. No sharing.

        │ EC2 #1      │     │ EC2 #2      │     │ EC2 #3      │
        │             │     │             │     │             │
        │ EBS Volume  │     │ EBS Volume  │     │ EBS Volume  │
        │ logo.png    │     │ logo.png    │     │ logo.png    │
        │ (copy 1)    │     │ (copy 2)    │     │ (copy 3)    │

    Problem: 3 separate copies of the same file!

## 2.1 The Problem with Instance-Local Storage

       Problem                  Explanation

    1. No sharing              Each instance has its own storage
    2. Duplicate data          Same files stored multiples times
    3. Manual Sync             You must update each copy manually in every instance
    4. Inconsistency           Different instances may have different versions
    5. Wasted space             Storage is duplicated

Let's see the simple analogy:

     Think you 3 friends are working in 3 separate offices:

       - Each has their own filling cabinet (EBS Volume)
       - If someone update a document, they must photocopy it and mail it to the other 2 offices also
       - If they forgot to do so, the other offices have old versions.

That is why this is getting very serious issue amongs the system.

And Then what EFS = ELASTIC FILE SYSTEM Provides that EBS doesn't :

      EFS provides a shared file system that multiple EC2 instances can access at the same time.

Like this I am going to show with the help of diagram:

     ---------     --------      --------
    | #1 EC2 |    | #2 EC2 |    | #3 EC2 |
     ---------     --------      --------
        |              |             |
        |              |             |
         ----------------------------
                       |
                       |
              --------------------
             |  EFS File system   |
             | (shared) photo.png |
             | (one copy of)      |
              --------------------

So we can see that in this approach all instance see the SAME File. One Copy. Always in SYNC

Just to give you all. A normal way to see EBS - EFS is:

      EBS = private storage for one instance.

      EFS = shared storage for many instances.

## 2.2 Shared storage Across Multiple EC2 Instances

Let's connect Know that EBS Volumes are attached to ONE EC2 instance at a time.

So if you have:

1. EC2-A with its own EBS Volume
2. EC2-B with its own EBS Volume

They cannot share files. Each has it own separate storage.

Now the Questions is: What if you want both EC2-A and EC2-B tp access the sames files?

That exactly what EFS solves:

Let me show with the diagram:

                  Users
                    |
         Application Load  balancer
               /          \
               |          |
               |          |
            EC2-A        EC2-B
              |            |
              |            |
               ------------
                  Amazon
                    EFS
                Shared files

    1. Users         : Those People who actually accessing  your application.

    2. Load balancer : Distributes traffic to EC2-A and EC2-B

    3. EC2-A, EC2-B  : Your applicayion servers
    Amazon EFS    : Shared files storage both servers can access

This means:

      Both the instance access the same files instead of maintaing indepndent copies.

Without EFS (What you already know):

     EC2-A → EBS Volume A → photo.png (copy 1)
     EC2-B → EBS Volume B → photo.png (copy 2)

Problem: Two copies. If one changes, the other doesn't know.

With EFS (The new solution) we are learning about:

       EC2-A --
        |---> EFS: photo.png (ONE copy)
       EC2-B --

Both see the same file. Always.

For example:

    If EC2-A writes a file to EFS, EC2-B can access that file through the same file system—subject to filesystem permissions and access configuration.

    Step 1: EC2-A writes "file1.pdf" to EFS
    Step 2: EC2-B reads "file2.pdf" from EFS
    Result: EC2-B sees the same file EC2-A wrote

But there is one catch here: (warning)

      EFS provides shared access to files, not automatic application-level synchronization.

## 2.3 Why EFS Is Useful

    In this part we will going to see why EFS is usefull.

A. Shared Application Files:

     Multiple application servers may need access to common files, including:

     1. user-uploaded images and documents
     2. Shared application assets
     3. Common file repositories
     4. Files processed by multiple worker instances

B. Horizontal Scalling:

     Horizontal scalling means adding more compute instancres to handle increased workloads.


     without  shared storage, every instance might needs its own copy  of the application's files.

     with EFS , Multpiple instances can access the same fike system.
          Like this:

              Add more instances
                      |
              Shared Amazon EFS
                      |
              Commin File Data

    This seprates the application's compute capacity from its shared file storage.

C. Storage That Grows with usage:

Okay listen, Firstly let's connect that you already know.

You already that witht EBS, you provision a specefix size:

      resource "aws_ebs_volume" "My-volume" {
        size = 20    # <- You must choose a fixed size
      }

So if you need more space, you must manually increase it (and if you want less, you cannot shrink it).

Now the Question is?

     What if you don't know how much storage you will need in future. What if it changes constantly?

     That's exactly EFS solves

The Core Difference:

     EBS                                   EFS
     You provision fixed size              It grows and chrinks automatically
     20 GiB means 20 GiB not more space    No fixed size - pay for what you use
     Mannual resize needed                 Automatic scaling

Let me show you with the visuals:

      EBS Volume:
      ---------------------------------------------------
     |   |||||||||||||||||||| (Total space)
     |   ||||||| (Used space)
     |
     |   Fixed at 20 GiB
     |     (you pay for 20 GiB even you only use 5 GiB)
      ---------------------------------------------------

      EFS File system:
      ------------------------------------------------------------------
    |   Grows and shrinks automatically
    |
    |      |||||||| (space)  <- 5 GiB used
    |      You pay only for what you use
    |
    |     Later if you want to use more 10 GiB:
    |
    |      it will automatocally increased without manual intervention.
    |       ||||||||||||||| (10 GiB space)
      ------------------------------------------------------------------

Think like that there is a water tank:

     1. EBS = A fixed-size tank. I buy a 100-litre tank. If I only use 20 litres, I still paid for 100 litres. That's not efficient and effective.

     2. EFS = A tank that expands and contracts based on how much water I need to put in that tank according to our needs. I Just have to pay only for the water that actually present in a tank.

This is the simple analogy you need to understand it. then you will be able to get the whole point.

But guysssss. let me tell you one thing that there is a twist here!

     Now as you all that EFS grows and shrink automatically, but it's not unlimited. There are still limits(quotas) and you have to pay (charges) for that also.

The Visuals:

        EFS File System
        │
        ├── Grows automatically
        │
        ├── But has limits (quotas)
        │   ├── Max file size
        │   ├── Max file system size
        │   └── Max throughput
        │
        └── And you pay for usage
             ├── Storage used
             ├── Throughput
             └── Requests

The One-Liner:

     "EBS = Fixed Size, you provioned it. means we decide how much space do we needed."

     "EFS = grows and shrink automatically. you pay for what you use. But quotas and charges still apply."

D. Decoupling Storage from Compute:

     Decoupled meaning: Storage and compute are separate. They are not tied together.

    You already know that with EBS, storage is attached to a specific EC2 instance.

         EC2 Instance -> EBS Volume (attached)

What happens if that EC2 instance fails?

    The EBS volume may survive, But it's tied to that instance lifecycle.

    You may need to detach and reattach it. It's not automatically available to a new instance.

Now the Question is: What if the application's files were stored separately from the instance?

That's exaclty what EFS solved.

Suppose this is the Scenario: (Already Choose EFS)

     An EC2 instance fails and must be replaced.

       Old EC2 instance
             |
             X Instance fails (failure)
             |
       New EC2 instance
             |
             |

        Same Amazon EFS
             |
             Existing Files

What Happen here:

     1. Old instance fails
     2. I launched a new EC2 instance
     3. The new instance mounts the same EFS file system
     4. All files are still there- no copying needed

     The files do not need to be copied from the failed instance because they are stored separately.

The Key Concept:

     Storage is decoupled from compute. The files live on EFS, not on the instance.

The two Architecture:

      Coupled (EBS - Old Way):

         ┌─────────────────────────────┐
         │  EC2 Instance               │
         │                             │
         │  ┌─────────────────────┐    │
         │  │   EBS Volume        │    │
         │  │   (Storage)         │    │
         │  │   files live here   │    │
         │  └─────────────────────┘    │
         │                             │
         │  Compute + Storage together │
         └─────────────────────────────┘

     Storage is INSIDE the instance's world. If the instance fails, storage is tied to it.

Decoupled (EFS - New Way):

       ┌─────────────────┐
       │  EC2 Instance   │
       │  (Compute only) │
       └────────┬────────┘
                │
                │ (mounts)
                ▼
       ┌─────────────────┐
       │   EFS           │
       │   (Storage)     │
       │   files live    │
       │   here          │
       └─────────────────┘

       Storage is SEPARATE from the instance. If the instance fails, storage is still there, untouched.

E. Managed File Storage

     AWS manages the underlying  EFS storage infrastructure.

     MEANS -> AWS handles all the physical storage, hardware, replication, and scalling behind the scenes. You don't see it, touch it, or manage it.

     You do not need to manually create and maintain individual storage disks for each application server to establish shared file access.

     MEANS -> You don't have to create a seprate disk for each EC2 instance just to share files between them. EFS gives you one shared file system that all instances can use.

     You remain responsible for configuring access, security groups, mount targets, permissions, backup policies, and application-level behaviour.

## 2.4 Why Not Uses EBS for Everything?

You already Know that:

      EBS = Block Storage attached to EC2 (private storage)

      EFS = Shared file storage for multiple instances

Now the question is: If EBS works fine, why not use it for everything?

    The answer is Simple: EBS and EFS are designed for different problems. They are not interchangable.

Let me Compare you with one table:

     ** Requirement                                     Appropirate Starting Point

      operating-sysetm disk for EC2                   EBS
      Block storage for an application or database    EBS
      Shared files accessed by multiple EC2 instances EFS
      Files that should remain available when an instance is replaced  EFS
      Shared storage using standard file-system access EFS**

Why EBS Cannot Replace EFS?

    Important Distinction: EBS volumes are generally shared writable file system for multiple EC2 instances.

What you might think Reality

"You can attach EBS to multiple EC2 instances" Not you cannot, Genrally EBS is designed for one instance

"I can use EBS as a shared file system" No. It is a block storage, not a shared file system

"EBS Multi-attach solves this" Only for specific volume types, and requires cluster-aware file system

## 2.5 Production Scenario

Consider a web application running on three EC2 instances behind an application Load Balancer.

Users upload documents, and background workers process those documents.

The requirements are:

     - Every application instance must access uploaded files.

     - Worker instances must process files from the same repository.

     - Replacing an EC2 instance must not remove the shared files.

     - Storage must grow as users upload more documents.

In this case Suitable Archtitecture is:

                           Users
                             |
                   Application load Balancer
                             |
                  -------------------------
               |             |              |
               EC2-A       EC2-B          EC2-C
               |             |              |
                  --------------------------
                             |
                        Amazon EFS
                             |
                     Shared Documents

All instances mount the shared EFS file system through appropirately configured mount targets and network access.

For production, you would also evaluate:

EFS encryption at rest and in transit

      - Network access through security groups

      - POSIX file permissions and IAM authorization where appropriate

      - Availability Zone placement and mount-target design

      - Backup and recovery requirements

      - Performance mode, throughput mode, and storage-class costs

"EFS is not automatically the best option for every workload. If an application needs a database engine, object storage, or high-performance block storage, a different service may be more appropriate."

## 2.6 Key Takeaway

Amazon EFS is useful when multiple compute instances need shared, persistent, elastic file storage. It separates shared file data from individual EC2 instances and supports architectures in which application servers can scale or be replaced without maintaining separate copies of the same files.

Remember: EFS solves the shared-file-storage problem. It does not replace every use case for EBS, S3, or a database.

## 3. How Amazon EFS Works

Amazon EFS Provides a shared file system that can be accessed by multiple clients over a network. AWS manages the underlying storage infrastructure, while you configure the file system, network connectivity, and access permissions.

## 3.1 High-Level Architecture

    An EFS architecture includes a file system, mount  targets, a VPC, and clients such as EC2 instances. Each client connects through an appropirate mount target in its network environment.

The Diagram:

             AWS VPC
    ┌─────────────────────────────────┐
    │                                 │
    │  Availability Zone A            │
    │  ┌──────────────┐               │
    │  │ EC2 Instance │               │
    │  └──────┬───────┘               │
    │         │ NFS                   │
    │  ┌──────▼───────┐               │
    │  │ Mount Target │               │
    │  └──────┬───────┘               │
    │         │                       │
    │         │                       │
    │  ┌──────▼───────────────────┐  │
    │  │       Amazon EFS          │  │
    │  │       File System         │  │
    │  └──────▲───────────────────┘  │
    │         │                       │
    │  ┌──────┴───────┐               │
    │  │ Mount Target │               │
    │  └──────▲───────┘               │
    │         │ NFS                   │
    │  ┌──────┴───────┐               │
    │  │ EC2 Instance │               │
    │  └──────────────┘               │
    │  Availability Zone B            │
    └─────────────────────────────────┘

The Main Components:

     Components                     What it does
     1. EFS File system             stores the shared files and directories
     2.  Mount Target                Provides a network endpoint through which clients access the file system
     3. EC2 instance                 Runs the application that reads and writes files
     4. VPC                          Provides  the network environment used for communication
     5. NFS Protocol                 Enables clients to access the remote file system

How Each Component Connects:

         EC2 Instance (AZ A)
                │
                │ NFS
                ▼
         Mount Target (AZ A)
               │
               │
               ▼
         EFS File System
               ▲
               │
         Mount Target (AZ B)
               ▲
               │ NFS
               │
         EC2 Instance (AZ B)

## 3.2 Create the EFS File System

let's connect this to what you already Know:

You already know that with EBS, you create a volume and specify it's size:

     resource "aws_ebs_volume" "My-Volume" {
          size = 20 # <- You must choose a fixed size
     }

Now with EFS, the first step is similar but different.

I create a file system, but i don't specify a fixed size. it grows and shrinks automatically.

What Happens in this step

    An EFS file system is created in AWS. it is the shared storage resource.

Step 1: Create EFS File System
|
|
AWS creates the file system
|
|
You get a filesystem ID: fs-0123456789abcdef0

The File System ID:

    It has its own  file system ID, such as -fs-0123456789abcdef0. This ID indentifies the EFS resource.

    Resource	        ID Format	                  Example
    EBS Volume	        vol-xxxxxxxxxxxxxxxxx	        vol-0a1b2c3d4e5f6g7h8
    EFS File System    fs-xxxxxxxxxxxxxxxxx	        fs-0123456789abcdef0
    EC2 Instance	   i-xxxxxxxxxxxxxxxxx	        i-0a1b2c3d4e5f6g7h8

     The ID is  how you refernce the file system later.

The Key Difference From EBS:

       Aspect              EBS                                    EFS
       Size                You specifies fixed size (20 GiB)     No fixed size grows\shrinks automatically

       Creation            Create volume + attach to Ec2         creates file system+ mount targets

       Access              Attached to one instance               Shared accross many instance


    "Unlike an EBS volume, you do not specify a fixed volume size when creating an EFS file system. Its storage usage grows and shrinks as data is added and removed."

And this how we create a EFS using AWS resources:

     resources "aws_efs_file_system" "My-efs" {
          creation_token = "My-efs"
          encrypted      = true

          tags {
               Name = "app-shared-storage"
          }
     }

     That single block creates the file system in AWS.

Important Arguments:

      1. Creation_token:  A unique name you give to your file system so AWS doesn't accidently create duplicates.

      2. encrypted - The Lock : Encrypts your data so no one can read it without the key.

      3. tags - The Labels: Labels you attach to your file system so you  can find it easily later.

      tags = {
         Name        = "my-app-efs"   # - Easy to find
         Environment = "production"   # - Which environment?
         Team        = "devops"       # - Who owns it?
      }

Important Warning:

       "At this stage, creating the file system alone does not mean an EC2 instance can access it. Network access must also be configured."

The Visual:

     Step 1:  Create EFS File System
                    |
                    |
             EFS File system
             ID -  ID: fs-0123456789abcdef0
             (created, but not accessible yet)
                    |
                    | Next step - Configure network access
                    |
     Step 2: Create Mount Targets
     Step 3: Configure Security Groups
     Step 4: Mount from EC2

Let me tell you with the help of Analogy:

    Think of a new office Building:

     Step1 : The Building is constructed (EFS File system create)
     But = No doors

     Step2 : Install doors and roads (Mount targets)

     Step3 : Give Keys to employees (Security groups)
     Step4 : Employees can enter (EC2 Mounts the file system)

Creating the Building is just the first step: You still need doors and keys.

The One-Liner

    "Step-1: Create the EFS file system. it has as ID(fs-xxx). No fixed size. But it's not accessible yet- network access must be configured next."

## 3.3 Step 2 - Create Mount Targets

Let's Connect this to what you already know

You already know that:

     - Step 1: You created the EFS file system (fs-fs-0123456789abcdef0)
     - But: The file system exists in AWS - it's not accessible yet

Now the questions: How does an Ec2 instance actually connect to it?

That's what mount targets solve.

Now you are thinking that what is mount Target?

     A mount target privides a network endpoint for accessing an EFS file system from a VPC.

Think of it like a doorway into the filesystem.

     without Mount Target:
     EFS File System (isolated, no way in)

     With Mount Target:
     EFS File System -> Mount Target (doorway) -> EC2 can Connect

Here one is Important thing that:

      Each mount target is associated with a subnet in a specific Availability Zone and has a network interface and private IP address.

      Subnet = A range of IP address in Your VPC(virtual private cloud)

Below are the visuals:

      EFS File System
             |
             | -- Mount Target - AZ A (us-east-1a)
             |         |
             |         |
             |          ---- Private IP: 10.1.0.50
             |
             | -- Mount Target - AZ B (us-east-1b)
             |         |
             |         |
             |          ---- Priavte IP: 10.1.1.50


     Each AZ gets its own mount target with its own IP address.

Now you might be thinking that why Multiple Mount Targets?

    let me give you an answer

        For a regional EFS file system, AWS recommened configuring mount tatgets in each availability zone where clients need access.

     Scenario	                  Mount Targets Needed
     EC2 in AZ A only	          One mount target in AZ A
     EC2 in AZ A and AZ B	     One mount target in AZ A + one in AZ B
     EC2 in 3 AZs	               Three mount targets (one per AZ)

Why?

     Because each EC2 instance connects to the mount target in its own AZ. This reduces latency and avoids cross-AZ data transfer costs.

## 3.4 Step 3 - Configure Network Access

EFS uses network connectivity to communicate with clients.

The client must be able to reach a mount target, and the security groups must be permit the required traffic.

For standard EFS NFS access, the important port is:

     Protocol           Port        Purpose
     TCP                2049        NFS communication between client and EFS mount target

A typical security group arrangement is:

      EC2 Security Group
          |
          | Outbound TCP 2049
          |
       EFS Mount Target Security Group
          |
          | Inbound TCP 2049
          |
        Amazon EFS

      The mount target security group should allow inbound TCP port 2049 from the intended EC2 client security group.

## 3.5 Step 4 - Mount EFS on the EC2 Instance

Lets Connect this to what you already Know

     You Already Know:

      - step 1: Created EFS file system (fs-0123456789abcdef0)
      - step 2: Created mount tragets ( the doorways)
      - step 3: Configure Security Groups (port 2049 allowed)

Now the question is: How does the EC2 instance actually use the EFS?

    That's what mounting solves.

What is Mounting?

    Mounting connects the remote file system to a directory on the instance's operating system.

Think of it like this:

    Without Mounting                       With Mounting
    EFS exists in AWS                       EFS appears as a folder on EC2

    EC2 cannot access it                    EC2 can read/write files

    Like a locked locker                    Like an open door with a path to walk through

The Mount Point

    The directory might be:-  /mnt/efs

On a suitably configured Linux EC2 instance, the mount operation can be performed with the EFS mount helper:

    sudo mkdir -p /mnt/efs - Linux command
    sudo mount -t efs fs-0123456789abcdef0:/ /mnt/efs

This example assumes the EFS mount helper is installed and configured and that the file system is reachable through the VPC.

After Mounting, applications can access the files through the mount directory.

                EC2 Operating System
                        |
                        |
                     /mnt/efs
                        |
               Remote EFS File System

The directory acts as the local access point, but the data is stored in EFS rather than on the instance's local disk.

## 3.6 Step 5 - Read and Write Files

Before this you already know that:

     We mounted EFS at /mnt/efs on Ec2 instance
     Now the folder exists, and it's conncted to EFS
     Next: We have to actually use it.

How do you actually use it?

That's what this step is about.

    Once Mounted, EFS works like a normal folder. You read and write files like you always do.

1. Writing a file (EC2-A)

Here we use linux command to write a file.

    echo "Hello from EC2-A" | sudo tee /mnt/efs/example.txt

    echo "Hello from EC2-A"        ->  creates the text
    | (Pipe command)               ->  Connect one command to another command
    sudo tee /mnt/efs/example.txt  -> Write the text to the EFS file

2.  Reading a file (EC2-B)

    Here also we are using linux command to read a file.

         cat /mnt/efs/example.txt

    Output:

          Hello from EC2-A

    cat command in Linux is used for read the content from any file.

The Visual:

        EC2-A
          |
          | Write example.txt
          |
        Amazon EFS
          |
          | Read example.txt
          |
        EC2-B

    Both clients access the same underlying file system. They do not need to transfer the file manually between instances.

     POSIX Permissions:  Linux file permission that control who can read, write, or execute a file.

## 3.7 step 6- Understand Availability Across AZs

As you Already Know

    You created a mount target in one subnet (one AZ)
    EC2 instances can read and write files through the mount target

Now the question is: What if EC2 instances are in different Availability Zones?

That's what this step explains.

What is Regional EFS file system?

      A regional EFS File system stores data redundantly across multiple Availability Zones within its AWS region.

       Region: us-east-1
       │
       ├── AZ A (us-east-1a)
       │       └── EFS data (copy 1)
       │
       ├── AZ B (us-east-1b)
       │       └── EFS data (copy 2)
       │
       └── AZ C (us-east-1c)
               └── EFS data (copy 3)

     Your data is stored in multiple AZs. If one AZ fails, your data is still available in another AZ.

What this means:

      "This allows supported clients in different Availability Zones to access the same file system, provided network connectivity and permissions are configured correctly."

## 3.8 Complete EFS ACCESS Flow

The Complete flow is:

      1. Create EFS File System
                 |
                 |
      2.  Create Mount Targets
                 |
                 |
      3. Configure Security Groups
                 |
                 |
     4.  Install Required Clients Tools
                 |
                 |
     5. Mount EFS on EC2
                 |
                 |
     6. Read and Write Files

For Terraform, the key dependency chain is:

     EFS File System
           |
           |
     EFS Mount Target
           |
           |
     Network Acess and client Configuration
           |
           |
     EC2 Mounts the file System

     This is a conceptual workflow, not a strict dependency graph for every Terraform resource.

     Security groups can be created before mount targets, and the exact dependencies depend on how the configuration references each resource.

## 3.9 Key Takeaway

The Core Idea:-

       Amazon EFS works by providing a shared file system that clients access over a network through using NFS.

The three Main Components:

      EFS File System:    Stores the shared Files

      Mount Traget:      Provide network endpoints

      EC2 instance:      Mounts the file system and access it through normal file operations.

What you need beyound the file system:

       "Creating the file system is only the first step: clients also need appropriate network connectivity, security rules, operating-system configuration, and permissions."

The complete Picture:

       EFS File System (stores files)
              │
              ▼
       Mount Target (network endpoint)
              │
              ▼
      EC2 Instance (mounts and accesses)
              │
              ▼
      Normal File Operations (read/write)

That's all from my side related to this topic :)

## 4. Important EFS Concepts

    Amazon EFS includes several Concepts that determine how a file system is accessed, secured, scaled, and maintained.

## 4.1 EFS File System

An EFS File system is the primary storage resource that holds and directories.

It has a unique file system ID, Such as:

        fs-0123456789abcdef0

Multiple authorized clients can access the same file system.

Unlike a typical EBS volume, EFS does not require you to provision a fixed storage capacity when creating the file system. Its storage usage adjusts as files are added and removed.

Remember: The file system stores the data; it does not automatically configure client connectivity.

## 4.2 Mount Target

A mount target is a network endpoint through which an EC2 instance or another supported client connects to EFS.

Each mount target is associated with a subnet and a security group.

Important points:

Mount targets provide network access to the file system.

They have network interfaces and private IP addresses.

They must be reachable from the clients that need access.

A Regional EFS file system supports one mount target per Availability Zone per VPC.

Remember: Creating an EFS file system and creating its mount targets are separate operations.

## 4.3 Regional vs One ZOne File systems

EFS provides two main storage availability options.

Feature Regional One Zone

Data storage Across multiple AZs In one AZ

Availability design Multi-AZ resilience Depends on one AZ

Typical use Production workloads needing multi-AZ resilience Workloads that can accept single-AZ storage availability

Cost Generally higher Generally lower

A Regional file system is usually the starting choice for production applications that require resilience across Availability Zones.

One Zone may be appropriate for development, test, or other workloads that can accept its availability limitations.

Important: Regional and One Zone describe the file system's storage placement, not the number of EC2 instances that can access it

## 4.4 Network File System (NFS)

EFS uses the Network File System protocol for standard file-system access.

NFS allows a client to access files on a remote server as though they were available through a mounted directory.

For standard EFS access, the important network port is:

Protocol Port Purpose

TCP 2049 NFS traffic

For example, an EC2 instance might access EFS through /mnt/efs.

EC2 Application
|
▼
/mnt/efs
|
▼
NFS over TCP
|
▼
EFS Mount Target
|
▼
EFS File System

## 4.5 VPC and Security Groups

EFS clients need network connectivity to a mount target.

The mount target's security group should permit inbound TCP port 2049 from the intended client security group. The client security group's outbound rules must also permit the connection.

Use narrowly scoped rules instead of allowing NFS access from all IP addresses.

Remember: A valid file system ID alone is insufficient. Network reachability and security rules must also be correct.

## 4.6 EFS Access Points

An EFS access point is an application-specific entry point into a file system.

It can provide:

A designated root directory for the application

Enforced POSIX user and group identity

Consistent access behavior for applications using that access point

For example, different applications can use different access points to access their designated directories within one file system.

An access point does not create a separate file system or an independent storage capacity.

Remember: An access point helps control how an application accesses a shared EFS file system.

## 4.7 Performance Mode

Performance mode determines how the file system is optimized for performance characteristics.

The main modes are:

General Purpose: Recommended for most workloads; designed to provide low latency.

Max I/O: Designed for workloads requiring highly parallelized access, with higher latency characteristics. AWS recommends evaluating Elastic throughput and General Purpose performance mode for many modern workloads.

Choose the mode based on the application's access patterns and performance requirements. Check current AWS service documentation before selecting a mode for a new deployment.

## 4.8 Throughput Mode

Throughput mode determines how EFS provides file-system throughput.

The main options include:

Elastic: Throughput automatically scales with workload activity within the service's limits.

Provisioned: You specify a throughput level independently of the amount of data stored, subject to service requirements.

Bursting: Throughput is related to the amount of data stored, with burst capacity governed by the service's credit model.

The right choice depends on workload activity, throughput requirements, and cost.

Important: Performance mode and throughput mode are different settings. Performance mode concerns file-system performance characteristics; throughput mode determines how throughput capacity is provided.

## 4.9 Encryption

EFS supports encryption at rest and encryption in transit.

Encryption at rest: Protects stored file data using AWS KMS-managed or customer-managed keys.

Encryption in transit: Protects data moving between a client and EFS when the client is configured to use TLS.

For production workloads, determine which encryption requirements apply and configure the file system and client mount accordingly.

## 4.10 EFS Storage Classes and Lifecycle Management

EFS supports storage classes intended for different access patterns, including frequently accessed data and data that is accessed less often.

Lifecycle management can transition eligible files to lower-cost storage classes based on configured policies.

This can reduce storage costs for suitable workloads, but retrieval and access characteristics should be considered when selecting a policy.

## 4.11 Backup and Recovery

EFS data can be protected using AWS Backup and other supported backup approaches.

A backup strategy should specify:

Backup frequency and retention

Recovery requirements

Whether backups must be protected from accidental deletion

How restoration will be tested

A Regional EFS file system provides multi-AZ storage resilience, but that is not a substitute for backups. Backups can help recover from accidental deletion, unwanted changes, or other logical data-loss events.

## 4.12 Key Takeaway

Before creating EFS with Terraform, understand the file system, mount targets, storage availability option, NFS networking, access points, performance and throughput modes, encryption, and backup strategy.

These concepts determine how the file system behaves in production and which Terraform arguments and related AWS resources you need.

## 5. Terraform Resource

    Terraform provides the aws_efs_file_system resource to create and manage an amazon EFS File System.

    Using this resource, We can configure the file system's encryption, performance mode, throughout mode, storage lifecycle policies, and tags.

## 5.1 Resource Structure

Basic Terraform resource structure>:

     resource "aws_efs_file_system" "example" {
          creation_token = "my-efs-file-system"

          ecrypted = true

          tags = {
               Name = "application-efs"
          }
     }

The resource consists of:

| Component             | Purpose                                            |
| --------------------- | -------------------------------------------------- |
| `resource`            | Declares an AWS resource                           |
| `aws_efs_file_system` | Terraform resource type                            |
| `example`             | Terraform local resource name                      |
| `creation_token`      | Unique identifier used during file-system creation |
| `encrypted`           | Enables encryption at rest                         |
| `tags`                | Adds metadata to the file system                   |

Terraform resource address:

aws_efs_file_system.example

## 5.2 Understanding creation_token

The creation_token is a unique identifier used when creating an EFS file system.

Example:

     creation_token = "application-efs-2026"

Important points:

    1. It can contain up to 64 characters
    2. It helps ensure indempotent file-system creation.
    3. It is optional because Terraform can generate one automatically.
    4. It is not the actual EFS file system ID.

Remember:

     The creation token identifies the creation request; AWS generates the actual file system ID.

## 5.3 Understanding encrypted

This argument controls encryption at rest.

    encrypted = true

When enabled, AWS encrypts the data stored in the EFS file system.

You can also specify a cutomer-managed AWS KMS Key:

    encrypted = true
    Kms_key_id = var.Kms_key_id

IF Kms_id is specified, encryption must be enabled.

For production environments, encryption should be considered as part of the storage security requirements.

## 5.4 Understanding performance_mode

    This argument defines the performance mode of the EFS file system.

performance_mode = "generalPurpose"

Available values:

Value Purpose

generalPurpose Suitable for most workloads and designed for low latency

maxIO Designed for highly parallelized workloads with different latency characteristics

The default is generalPurpose.

Choose the mode according to the application's workload requirements.

## 5.5 Understanding throughput_mode

This argument determines how throughput capacity is provided.

    throughput_mode = "elastic"

Available values:

Mode Purpose
bursting Throughput is related to the amount of data stored and burst credits

provisioned You specify the desired throughput capacity

elastic Throughput automatically scales with workload activity withthin service limits.

For provisioned throughput, configure:

throughput_mode = "provisioned"
provisioned_throughput_in_mibps = 10

Important:

      provisioned_throughput_in_mibps is applicable when the throughput mode is provisioned.

## 5.6 Understanding availability_zone_name

This argument is used when creating an EFS file system with One Zone storage.

Example:

      availability_zone_name = "us-east-1a"

It identifies the Availability Zone in which the One Zone file system is created.

For a Regional EFS file system, you normally omit this argument.

## 5.7 Understanding tags

Tags help organize and identify AWS resources

Example:

     tags = {
          Name = "application-efs"
          Environment = "development"
          ManagedBy = "Terraform"
     }

Tags are useful for:

    1. Resource identification
    2. Environment classification
    3. Cost allocation
    4. Infrastructure management

## 5.8 Important attributes

After creating the file system, Terraform exposes useful attributes.

    Attribute                 Purpose
    id                        Unique EFS file system ID
    arn                       Amazon Resource Name
    dns_name                  DNS name associated with the file system
    owner_id                  AWS account that owns the file system
    number_of_mount_targets   Current number of mount targets

Example resource reference:

    aws_efs_file_system.example.id

This returns the generated EFS file system ID.

       You can use this attribute when configuring dependent resources such as EFS mount targets.

## 5.9 Complete Basic Configuration

     resource "aws_efs_file_system" "application_efs" {
          creation_token = "application-efs-2026"

          encrypted = true
          performance_mode = "generalPurpose"
          throughput_mode = "elastic"

          tags = {
               Name        = "application-efs"
               Environment = "development"
               ManageBy    = "terraform"
          }
     }

This configuration creates an encrypted Regional EFS file system using general purpose performance mode and elastic throughput.

it does not create mount targets or configure EC2 access. Those are separate resources and configurations.

## 5.10 Key takeaway

The aws_efs_file_system resource creates and manages the primary EFS storage resource.

Its important arguments control encryption, performance, throughput, storage placement, and resource metadata.

Remember:

Creating the EFS file system is only the first step. To make it accessible to EC2 instances, you must configure mount targets, networking, security groups, and client-side mounting.

## 6 Terraform behaviour

Terraform manages Amazon EFS by comparing the desored configuration, Terraform state, and actual AWS infrastructure.

It determines whether the EFS file system needs to be created, updated, replaced, or destroyed.

## 7.1 Initial Resource Creation

When an EFS resource is defined for the first time, Terraform checks whether it is already managed in the current state.

Example:

     resource "aws_efs_file_system" "application_efs" {

          encrypted          = true
          preformance_mode   = "generalPurpose"
          throughput_mode    = "elastic"

          tags = {
               Name = "application-efs"
          }
     }

Run:

     terraform init
     terraform validate
     terraform plan

Expected plan representation:

    + resource "aws_efs_file_system" "application_efs" {
    + encrypted        = true
    + performance_mode = "generalPurpose"
    + throughput_mode  = "elastic"
    + id               = (known after apply)

}

The + symbol indicates that Terraform plans to create the resource.

## 7.2 Resource Creation Using Apply

After reviewing the plan, execute:

       terraform apply

Terraform sends the required API request to AWS to create the EFS file system.

AWS generates a unique file system ID.

Example:

    fs-0123456789abcdef0

Creation flow:

     Terraform Configuration
         |
         v
     terraform plan
         |
         v
    terraform apply
         |
         v
    AWS EFS Created
         |
         v
    File System ID Generated
         |
         v
    Terraform State Updated

Important: Creating an EFS file system does not automatically create mount targets or configure EC2 access.

## 7.3 Terraform State Management

Terraform maintains a state file to track the resources it manages.

After successfully creating EFS, you can inspect the state.

List resources:

     terraform state list

Expected Output:

     aws_efs_file_system.application_efs

Inspect the resources:

     terraform state show aws_efs_file_system.application_efs

You can examine attributes such as:

    1. File system ID
    2. ARN
    3. Encryption configuration
    4. Performance mode
    5. Throughput mode
    6. Tags

State allows Terraform to compare the configuration with the resources it manages.

PRODUCTION NOTE:

Protect the state file because it can contain sensitive infrastructure information. For team environments, use a properly secured remote backend with state locking where supported.

## 7.4 Resource References and Implicit Dependencies

EFS commonly depends on other AWS infrastructure resources.

For Example:

    resource "aws_efs_mount_target" "application_mount" {
     encrypted = "true"
    }

     resource "aws_efs_mount_target" "application_mount" {
          file_system_id  = aws_efs_file_system.application_efs.id
          subnet_id       = aws_subnet.private.id
          security_groups = [aws_security_group.efs.id]
     }

Here the Reference is:

       Terraform understands that the EFS file system must exist before its mount target can be created.

       Dependency:

              EFS File System
                    |
                    |
              EFS Mount Target


Terraform create the resource in dependency order and reverses that order during destruction.

## 7.5 In-place Updates

When a supported arguments changes, terraform may update the existing EFS file system without replacing it.

For example- changing tags:

original:

        tags = {
          Name = "application-efs"
        }

Updated:

    tags = {
       Name        = "application-efs"
       Environment = "production"
    }

Terraform detects the difference and plans an in-place update.

Typical plan symbol:

    ~ update in-place

The existing file system remains the same.

## 7.6 Resource Replacement

Some configuration changes may require Terraform to replace an existing resource.

Terraform represents replacement using:

    -/+ destroy and then create replacement

Conceptually:

    Existing EFS File System
             |
             v
          Destroy
             |
             v
      Create New EFS

-This is especially important for persistent storage.

-Before approving a replacement, investigate:

-Whether the existing file system contains important data.

-Whether a backup is available.

-Whether applications depend on the existing file system.

-Whether mount targets and dependent resources need migration.

-Whether downtime is acceptable.

Important:

Do not assume that Terraform replacement automatically transfers data from the old EFS file system to the new one.

## 7.7 Resource Destruction

If an EFS resource is removed from terraform configuration while still managed in state, terraform generally plans to destroy it.

Example:

      resource "aws_efs_file_system" "application_efs" {
          encrypted = true
      }

     If this resource is removed from main.tf. Terraform detects that it is no longer part of the desired configuration.

Typical plan representation:

    - destroy

Before applying, verify that:

1. The file system is no longer required.
2. Important data has been backed up
3. Application no longer depend on it.
4. Associated mounts targets and other dependent resources are hanled correctly.

## 7.8 Lifecycle Protection

For important Terraform from planning destruction while the protection rule remains in the configuration.

It is useful for reducing accidental deletion risk.

However:

      1. It does not prevent directly through AWS.
      2. Removing the resource configuration also removes the protection rule.
      3. It does not replace backups or recovery planning.

## 7.9 Terraform Referesh and drift Detection

Infrastructure drift occurs when actual AWS infrastructure changes outside Terraform.

For example:

1.  Someone changes EFS targets directly in AWS.
2.  Someone modifies throughput settings through the AWS console.
3.  Another automation pocess changes a managed resource.

Terraform can detect differences during plannig.

RUN:

        terraform plan

Terraform refereshes its knowledge of managed resources and compares the actual infrastructure with the desired configuration.

You can also use:

        terraform plan -referesh-only

This generates a plan focused on updating Terraform state to reflect remote infrastructure changes.

Remember:
Drift detection helps identify differences; it does not automatically mean Terraform should overwrite every external change.

## 7.10 Important Terraform Commands

Command Purpose
terraform init initializes the working directory
terraform validate check configuration validity
terrafirm fmt formats Terraform files
terraform plan show proposes infrastructure changes
terraform apply shows approved changes
terraform state list Lists managed resources
terraform statw show Displays a resource in state
terraform plan -refresh-only Plans state updates based on remote infrastructure

## 8 What happens When Configuration Changes?

Terraform continously compares the desired configuration with the existing AWS Infrastructure.

When you modify an EFS configuration, Terraform determines whether the existing file system can be updated or whether a new resources is required.

For EFS, understanding these changes is important because the file system may contain persistent application data.

## 8.1 Changing Tags

Suppose your original configuration is:

       tags = {
          Name = "application-efs"
       }

You update it to:

       tags = {
          Name = "application-efs"
          Environment = "production"
       }

Run:

      Terraform plan

Expected plan representation:

     ~ resource "aws_efs_file_system" "application_efs" {
     + tags = {
        + "Environment" = "production"
        + "Name"        = "application-efs"
       }
    }

What happens?

1.  Terraform detects the tag change.
2.  The existing EFS file system is updated.
3.  The file system ID remains unchanged.
4.  Existing files are not recreated or deleted.

This is an in-place update.

## Changing Encryption Settings

Suppose your original configuration is:

    encrypted = false

You change it to:

    encrypted = true

Important:

       EFS encyption at rest is selected when the file system is created. You cannot simply enable encryption on an existing file system through a normal in-place update.

       Changing this setting require a migration strategy involving a new encrypted file system and data transfer.

Conceptually:

     Existing EFS (Unencrypted)
               |
     Create New EFS (Encrypted)
               |
     Transfer Existing Data
               |
     Update Application Access
               |
        Verify New EFS

The same caution applies when changing the encryption key: do not assume that changing kms_key_id will update the existing file system in place.

Production consideration:

     Plan the migration, data synchronization, application cutover, and rollback strategy before replacing the storage resource.

## 8.3 Changing Performance Mode

Suppose your configuration uses:

       performance_mode = "generalPurpose"

You attempt to change it to:

       performance_mode = "maxIO"

EFS performance mode is selected during file-system creation and cannot simply be changed on an exsting file system.

A new file system may be required.

          Existing EFS
                |
    Create New EFS with Desired Mode
                |
          Migrate Data
                |
          Switch Applications

Remember:

      Performance mode is an architectural decision.Choose it according to workload requirements before creating the file system.

## 8.4 Changing Throughput Mode

Suppose your original configuration is:

      throughput_mode = "elastic"

You change it to:

      throughout_mode         = "provisioned"
      provisioned_throughput  = 10

Terraform detects the configuration change.

Expected plan representation:

    ~ resource "aws_efs_file_system" "application_efs" {
    ~ throughput_mode                 = "elastic" -> "provisioned"
    + provisioned_throughput_in_mibps = 10

}

What happens?

      Terraform updates the throughput configuration.

      The existing file system remains in place.

      Existing files remain available.

      The throughput configuration changes according to the selected mode.

You can also change provisioned throughput without replacing the file system, subject to AWS service limits and requirements.

## 8.5 Changine Lifecycle Policy

Original configiration:

     lifecycle_policy {
          transition_to_ia = "AFTER_30_DAYS"
     }

Updated configuration:

      lifecycle_policy {
          transition_to_ia = "AFTER_60_DAYS"
      }

Terraform detects the lifecycle policy change and updates the file system configuration:

What happens?

       1. The lifecycle policy is modified.
       2. The existing file system remains.
       3. Eligible files follow the updated transition policy.
       4. Existing files are not immediately moved because the configuration changed.

    Lifecycle policies control storage-class tansitions based on file access and eligibility.

## 8.6 Changing storage availability configuration

Suppose you created a regional EFS file system and later decide that you want one Zone storage.

These are different storage availability configurations.

You cannot simply convert an existing regional file system into a one zone file system through an ordinary in-palce update.

    You need to create a new file system with the desired storage configuration and migrate the data.

Example One Zone configuration:

    resource "aws_efs_file_system" "application_efs" {
     availability_zone_name = "us-east-1a"
     encrypted              = true
    }

Important:

     Changing the availability zone placement of a One zone file system is not an ordinary update either. Plan a migration when changing the storage placement.

## 8.7 Practical Change-Management Workflow

    When we modify EFS configuration, Just follow this process:

            Modify Terraform COnfiguration
                        |
                        |
                  terraform fmt
                        |
                        |
                  terraform validate
                        |
                        |
               Inspect Planned changes
                        |
                        |
               +-----------------+
                |                |
            Safe Update        Replacement
                |                |
                |                |
              Review         Plan Migration
                |                |
                +-------+--------+
                        |
                        |
                 terraform apply
                        |
                        |
                 Verify AWS EFS


     Do not apply a replacement or destruction plan until you understand its impact on existing data and applications.

## 9 Practical Example: Deploying Amazon EFS with terraform

We'll build a small but relaistic AWS infrastructure lab.

Scenario:

        You have two EC2 instances running a web application. Both instances need access to the same shared directory so that files uploaded through one instance can be accessed by the other.

We'll use Amazon EFS as the shared storage layer.

Architecture:

                 Application User
                         |
                         |
               Application Load Balancer
                         |
                         |
         EC2-A  ------------------- EC2-B
         AZs A  ------------------- AZs B
                         |
                         |
         + ----------------------------- +
         |          Amazon EFS          |
         |     Shared File storage      |
         +------------------------------+

     Conceptual application architecture. We will build the EFS storage and connectivity first; the load balancer and EC2 instances are separate infrastructure components.

We'll implement this progressively rather than creating everything in one large Terraform file.

## 9.1 Practical lab - requirements

Before writing Terraform code, understand what we are building.

     Component                  Responsibility

     EFS File system             Stores shared files
     EFS Security Group          Controls NFS access
     EFS Mount Targets           Provide network endpoints
     EC2 Instances               Access Shared files
     VPC                         Provide network

Prequisities:

    You should have:

        1. An AWS VPC
        2. Two private subnets in different Availability Zones.
        3. An EC2 security group for the application instances.
        4. Two EC2 instances, or an existing EC2 instance for initial testing.
        5. AWS CLI and Terraform configured

For this lab, we will reuse the VPC, subnets, and EC2 security group rather than creating another VPC.

## 9.2 Define the Terraform variables

Create variables.tf

      variable "aws_region" {
          description = "AWS Regions"
          type        = string
          default     = "us-east-1"
      }
     -----------------------------------------------
      variable "vpc_id" {
          description = "Existing VPC ID"
          type        = string
      }
     -----------------------------------------------
      variable "ec2_security_group_id" {
          description = "Security group attached to EC2 instances"
          type        = string
      }
     -----------------------------------------------
      varible "efs_subnet_ids" {
          description = "One  private subnet ID per Availability Zone"
          type        = map(string)
      }

Example: terraform.tfvars

            aws_region            = "us-east-1"
            vpc_id                = "vpc-xxxxxxxx"
            ec2_security_group_id = "sg-xxxxxxxx"

            efs_subnet_ids = {
            us-east-1a = "subnet-aaaaaaaa"
            us-east-1b = "subnet-bbbbbbbb"
       }

These are placeholders. Replace them with IDs from your AWS account.

## 9.3 Create the EFS File System

Create main.tf.

     resource "aws_efs_file_system" "application_efs" {
     creation_token = "application-efs-lab"

     encrypted        = true
     performance_mode = "generalPurpose"
     throughput_mode  = "elastic"

     tags = {
       Name        = "application-efs"
       Environment = "development"
       ManagedBy   = "Terraform"
     }
    }

WHat happen here?

1.  AWS creates an EFS file system.
2.  Encryption at rest is enabled
3.  General purpose performance mode is enabled
4.  Elastic throughput is enabled
5.  AWS generates the actuall EFS file system ID.

At this point, the file system exists, but EC2 cannot access it until we configure networking and mount targets.

## 9.4 Create the EFS Security Group

     resource "aws_security_group" "efs" {
     name        = "application-efs-sg"
     description = "Allow NFS access from application EC2 instances"
     vpc_id      = var.vpc_id

    ingress {
    description     = "Allow NFS from application EC2 instances"
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [var.ec2_security_group_id]
    }

     tags = {
     Name        = "application-efs-sg"
    Environment = "development"
    }
   }


  Why Port 2049?
    
    EFS uses NFS (Network File System) for standard file access.

    TCP port 2049 is used for communication between EC2 clients and EFS mount targets.

    The security rule allows inbound NFS traffic only from the specified EC2 security group.

    Also ensure the EC2 security group permits outbound TCP 2049.

9.5 Create EFS Mount Targets

  Now create mount targets in both Availability Zones.

    resource "aws_efs_mount_target" "application_mount" {
     for_each = var.efs_subnet_ids

     file_system_id  = aws_efs_file_system.application_efs.id
     subnet_id       = each.value
     security_groups = [aws_security_group.efs.id]
  }

  Understand this resource carefully.

  Argument                    	Purpose
  for_each                         creates one mount target for each subnet entry
  file_system_id                   identifies the EFS file system
  subnet_id                        Specifies the subnet for the mount target 
  security_groups                   Controls network access to the mount target

  The file_system_id reference creates an implicit dependency on the EFS file system.

  The security group reference creates another dependency.


  Conceptually:

        EFS File System
              |
              |
       +-------------------+
       |                   |
       v                   v
    Mount Target A       Mount Target B
       |                   |
    Subnet A             Subnet B
       |                   |
    AZ us-east-1a       AZ us-east-1b


    For a Regional file system, use one mount target per Availability Zone in which clients need access.

## 9.6 Create Terraform Outputs

    Create  outputs.tf .

       output "efs_file_system_id" {
       description = "EFS file system ID"
      value       = aws_efs_file_system.application_efs.id
    }

      output "efs_file_system_arn" {
      description = "EFS file system ARN"
      value       = aws_efs_file_system.application_efs.arn
   }

     output "efs_mount_target_ips" {
     description = "Private IP addresses of EFS mount targets"
     value = {
     for az, target in aws_efs_mount_target.application_mount :
    az => target.ip_address
   }
  }

  These outputs allow you to retrieve the generated EFS details after deployment.

## 9.7 Understand the complete Terraform Configuration
    
    Your resource dependency structure is:

          VPC (Existing)
               |
     +-------------------------+
     |                         |
     v                         v
    EC2 Security Group     Private Subnets
    (Existing)             (Existing)
        |
        | Referenced by
        v
       EFS Security Group
        |
        |
     +-----------------------------+
     |                             |
     v                             v
    EFS File System          EFS Mount Targets
                              |
                              |
                         Subnet A / B

    The actual dependency graph also includes the EFS file system reference and the security group reference in each mount target.


## 9.8 Initialize and Validate Terraform

  Run:
      
        terraform fmt
        terraform init 
        terraform validate 
  
  Then inspect the execution plan:
    
       terraform plan

   
   Expected summary, assuming none of these resources already exist in Terraform state:

    
    Plan: 4 to add, 0 to change, 0 to destroy.

 The four resources are:

      1. One EFS file system.
      2. One EFS security group.
      3. Two EFS mount targets.

      The actual output will include additional attributes.

   Before applying, verify:

    - The subnet IDs belong to the specified VPC.
    - The subnets are in different Availability Zones.
    - The EC2 security group belongs to the same VPC.
    - The NFS security-group rule references the correct EC2 security group.

## 9.9 Apply the Configuration

Once the plan is correct:
  
  terraform apply

   Terraform creates the file system, security group, and mount targets in dependency order.

   Wait until the mount targets become available before attempting to mount EFS from EC2.

## 9.10 Verfiy the EFS Resources
   Check Terraform state:
       
       terraform state list
    
 Expected output:
     
      aws_efs_file_system.application_efs
      aws_security_group.efs
      aws_efs_mount_target.application_mount["us-east-1a"]
      aws_efs_mount_target.application_mount["us-east-1b"]


Check the EFS file system ID:
   
    terraform output efs_file_system_id

Check mount target IP addresses:

    terraform output efs_mount_target_ips

You can also verify the resources in the AWS Console under Amazon EFS.

## 9.11 Mount EFS on EC2
    
 Now we move from Terraform infrastructure creation to operating-system configuration.

  On a Linux EC2 instance:

  Step 1: Install the EFS mount helper.

  For Amazon Linux 2023:

  Step 1: Install the EFS mount helper.

  For Amazon Linux 2023:

  sudo dnf install -y amazon-efs-utils

     sudo dnf install -y amazon-efs-utils
 
 Step 2: Create a mount directory.

      sudo mkdir -p /mnt/efs

Step 3: Mount the EFS file system.

   Replace the example ID with your actual EFS ID:
      
         sudo mount -t efs -o tls fs-xxxxxxxx:/ /mnt/efs
   This uses TLS to encrypt data in transit.

Step 4: Verify the mount.
  
     df -hT /mnt/efs

  You can also run:
     
      mount | grep efs

## 9.12 Test Shared Storage Between Two EC2 Instances
  
On EC2-A:

         echo "Hello from EC2-A" | sudo tee /mnt/efs/test.txt

On EC2-B, after mounting the same EFS file system:
         
         cat /mnt/efs/test.txt

Expected output:


      Hello from EC2-A

Expected result

 EC2-B can read the file created by EC2-A through the shared EFS file system.

 This demonstrates the main purpose of EFS: shared file access across multiple compute instances.
## 9.13 Clean Up Resources

   After completing the lab, inspect the infrastructure:

       terraform plan -destroy

   
   If you no longer need the resources, you can remove them:
       
       terraform destroy

  Important: Destroying the EFS file system deletes its stored data. Back up anything you need before cleanup. Also ensure no other clients or resources depend on the file system.
## 9.14 Key Takeaway

 This practical lab demonstrates how Terraform can create an encrypted EFS file system, configure secure NFS access, create mount targets across Availability Zones, and enable EC2 instances to share files.

The important distinction is:
- Terraform creates and manages the AWS infrastructure.
- Mount targets provide network connectivity.
- Security groups control NFS traffic.
- Linux mounts the file system.
- Applications read and write shared files.

## 10. Common Mistakes in Amazon EFS

### 10.1 Creating an EFS File System Without Mount Targets

Creating an EFS file system does not automatically make it accessible to EC2 instances.

**Why it happens:**  
The EFS file system is the storage layer. Mount targets provide network access from the VPC.

**How to avoid it:**
- Create mount targets in the required Availability Zones.
- Ensure the EC2 instances can reach those mount targets.
- Verify that the mount target is available before attempting to mount EFS.

### 10.2 Incorrect Security Group Configuration

EFS uses NFS, which requires TCP port `2049`.

**Common mistakes:**
- Missing inbound TCP 2049 rule on the EFS security group.
- Allowing traffic from the wrong EC2 security group.
- Restrictive EC2 outbound rules blocking TCP 2049.

**How to avoid it:**

Allow inbound NFS traffic from the intended EC2 security group:

```hcl
ingress {
  from_port       = 2049
  to_port         = 2049
  protocol        = "tcp"
  security_groups = [var.ec2_security_group_id]
}
```

Keep access restricted to trusted clients rather than opening NFS to the entire internet.

### 10.3 Using Subnets From Different VPCs

EFS mount targets must be created in subnets belonging to the VPC associated with the file system.

**How to avoid it:**
- Verify that all mount target subnets belong to the intended VPC.
- Ensure the EC2 instances have network connectivity to the EFS mount targets.

### 10.4 Creating Multiple Mount Targets in the Same Availability Zone

For a Regional EFS file system, you can create only one mount target per Availability Zone in a VPC.

**How to avoid it:**
- Create one mount target per required AZ.
- Use subnets from distinct Availability Zones.

### 10.5 Forgetting to Install the EFS Mount Helper

Creating EFS and mount targets does not automatically mount the file system on EC2.

**How to avoid it:**

Install the EFS utilities on supported Amazon Linux systems:

```bash
sudo dnf install -y amazon-efs-utils
```

Then mount the file system:

```bash
sudo mkdir -p /mnt/efs

sudo mount -t efs -o tls fs-xxxxxxxx:/ /mnt/efs
```

### 10.6 Incorrect File System Permissions

Successfully mounting EFS does not guarantee that an application can read or write files.

**Why it happens:**
- Incorrect Linux ownership.
- Incorrect file permissions.
- Different users running applications on different EC2 instances.

**How to avoid it:**
- Configure appropriate Linux ownership and permissions.
- Understand POSIX permissions.
- Consider EFS Access Points for controlled application access.

### 10.7 Assuming EFS Is a Backup Solution

EFS provides managed, durable file storage, but it should not be treated as a complete backup strategy.

**How to avoid it:**
- Configure EFS backups using AWS Backup where appropriate.
- Define recovery requirements.
- Test restoration procedures.

### 10.8 Choosing the Wrong Throughput Mode

Selecting a throughput mode without understanding the application's workload can lead to unnecessary costs or performance limitations.

**How to avoid it:**
- Understand Elastic, Provisioned, and Bursting throughput.
- Review workload requirements.
- Monitor actual throughput consumption.

### 10.9 Accidentally Destroying EFS Data

Removing an EFS resource from Terraform configuration can result in Terraform planning its destruction.

**How to avoid it:**
- Review `terraform plan` before applying.
- Use `prevent_destroy` where appropriate.
- Confirm backups and recovery requirements before deleting production file systems.

Example:

```hcl
lifecycle {
  prevent_destroy = true
}
```

Remember: `prevent_destroy` is a safeguard, not a backup. Removing the resource configuration can also remove this protection.

### 10.10 Ignoring Terraform Dependencies

Creating mount targets before the EFS file system exists can cause dependency problems if references are not configured correctly.

**How to avoid it:**

Reference the file system directly:

```hcl
resource "aws_efs_mount_target" "example" {
  file_system_id  = aws_efs_file_system.example.id
  subnet_id       = var.subnet_id
  security_groups = [aws_security_group.efs.id]
}
```

Terraform automatically creates the required dependency relationships.

### Key Takeaways

- EFS requires mount targets for network access.
- NFS communication uses TCP port 2049.
- Mount targets must use valid subnets in the correct VPC.
- Linux permissions still control file access.
- EFS should have an appropriate backup strategy.
- Review Terraform plans carefully before changing or destroying EFS resources.



# 11. Troubleshooting Amazon EFS

## 11.1 EFS Mount Command Fails

**Problem:** The EC2 instance cannot mount the EFS file system.

Example:

```bash
sudo mount -t efs -o tls fs-xxxxxxxx:/ /mnt/efs
```

**Possible causes:**
- EFS mount helper is not installed.
- Incorrect file system ID.
- No mount target exists in the required Availability Zone.
- Network connectivity is unavailable.
- Security group rules are incorrect.

**Investigation:**

Check whether EFS utilities are installed:

```bash
which mount.efs
```

Check available mount targets:

```bash
aws efs describe-mount-targets \
  --file-system-id fs-xxxxxxxx
```

**Resolution:**
- Install `amazon-efs-utils`.
- Verify the file system ID.
- Ensure mount targets exist.
- Check security groups and network connectivity.

## 11.2 Connection Timeout While Mounting EFS

**Problem:** The mount command hangs or returns a connection timeout.

Example:

```text
Connection timed out
```

**Possible causes:**
- TCP port 2049 is blocked.
- EFS security group does not allow inbound NFS traffic.
- EC2 security group outbound traffic is restricted.
- Network ACL rules block traffic.
- Incorrect routing or network configuration.

**Investigation:**

Check NFS connectivity:

```bash
nc -zv <EFS-MOUNT-TARGET-IP> 2049
```

Check security group rules:

```bash
aws ec2 describe-security-groups \
  --group-ids sg-xxxxxxxx
```

**Resolution:**
- Allow inbound TCP 2049 on the EFS security group from the EC2 security group.
- Verify EC2 outbound rules.
- Check network ACLs and routing.
- Confirm that the mount target is available.

## 11.3 Permission Denied While Accessing EFS

**Problem:** EFS mounts successfully, but the application cannot create or modify files.

Example:

```text
Permission denied
```

**Possible causes:**
- Incorrect Linux ownership.
- Incorrect directory permissions.
- Application runs under a different Linux user.
- EFS Access Point enforces a different POSIX identity.

**Investigation:**

Check mounted file systems:

```bash
df -h
```

Check directory permissions:

```bash
ls -ld /mnt/efs
```

Check the current user:

```bash
whoami
```

**Resolution:**

Review ownership and permissions. For example:

```bash
sudo chown ec2-user:ec2-user /mnt/efs
sudo chmod 755 /mnt/efs
```

Use appropriate permissions for the application rather than applying broad permissions such as `777`.

## 11.4 EC2 Cannot Reach the EFS Mount Target

**Problem:** The EC2 instance cannot establish a connection to EFS.

**Possible causes:**
- EC2 and EFS are configured in different VPCs without connectivity.
- Mount target is in an incorrect subnet.
- Security group rules are incorrect.
- Network ACLs block traffic.

**Investigation:**

Check the EC2 instance's VPC and subnet:

```bash
aws ec2 describe-instances \
  --instance-ids i-xxxxxxxx \
  --query "Reservations[].Instances[].{VPC:VpcId,Subnet:SubnetId}"
```

Check EFS mount targets:

```bash
aws efs describe-mount-targets \
  --file-system-id fs-xxxxxxxx
```

**Resolution:**
- Verify VPC configuration.
- Verify subnet placement.
- Check security groups and network ACLs.
- Ensure network connectivity exists between the client and mount target.

## 11.5 Terraform Fails to Create an EFS Mount Target

**Problem:** Terraform returns an error while creating `aws_efs_mount_target`.

Example:

```text
Error creating EFS mount target
```

**Possible causes:**
- Invalid file system ID.
- Subnet belongs to a different VPC.
- Invalid security group.
- Another mount target already exists in the same Availability Zone for that VPC.
- AWS service limits or resource constraints.

**Investigation:**

Run:

```bash
terraform validate
terraform plan
```

Check existing mount targets:

```bash
aws efs describe-mount-targets \
  --file-system-id fs-xxxxxxxx
```

Inspect Terraform resource configuration:

```bash
terraform state show aws_efs_file_system.example
```

**Resolution:**
- Verify the file system reference.
- Confirm the subnet belongs to the correct VPC.
- Verify security group IDs.
- Ensure only one mount target exists per AZ in the VPC.
- Review the exact AWS API error before changing configuration.

## 11.6 EFS DNS Resolution Issues

**Problem:** The EC2 instance cannot resolve the EFS DNS name.

**Possible causes:**
- VPC DNS resolution is disabled.
- VPC DNS hostnames are disabled.
- Incorrect file system ID or DNS name.
- Missing or unavailable mount target configuration.

**Investigation:**

Check DNS resolution:

```bash
nslookup fs-xxxxxxxx.efs.us-east-1.amazonaws.com
```

Alternatively:

```bash
dig fs-xxxxxxxx.efs.us-east-1.amazonaws.com
```

**Resolution:**
- Verify VPC DNS support and DNS hostnames.
- Verify the EFS file system ID and region.
- Confirm mount targets are available.
- Check the VPC DNS configuration.

## 11.7 EFS Mounts Successfully but Files Are Not Visible on Another EC2

**Problem:** An application writes files through one EC2 instance, but another EC2 instance cannot see them.

**Possible causes:**
- Both instances are not mounting the same EFS file system.
- One instance is using a different mount point.
- Application is writing to a local directory instead of EFS.
- File permissions prevent access.

**Investigation:**

On both EC2 instances:

```bash
df -h
```

Check the mount:

```bash
mount | grep efs
```

Check the file system contents:

```bash
ls -la /mnt/efs
```

**Resolution:**
- Confirm both instances mount the same EFS file system.
- Verify the application writes to the EFS mount point.
- Check Linux ownership and permissions.

## 11.8 EFS Mount Target Is Not Available

**Problem:** An EFS mount target is not in the available state.

**Possible causes:**
- AWS is still creating the mount target.
- Incorrect subnet or security group configuration.
- AWS service-side issue.

**Investigation:**

```bash
aws efs describe-mount-targets \
  --file-system-id fs-xxxxxxxx
```

Check the returned `LifeCycleState`.

**Resolution:**
- Wait for the mount target to become available.
- Verify the subnet and security group.
- Review AWS service errors if the state does not progress.

## 11.9 Useful Troubleshooting Commands

| Command | Purpose |
|---|---|
| `df -h` | Check mounted file systems |
| `mount \| grep efs` | Check EFS mounts |
| `ls -ld /mnt/efs` | Inspect directory permissions |
| `whoami` | Check current Linux user |
| `nc -zv <IP> 2049` | Test NFS connectivity |
| `nslookup <EFS-DNS>` | Test DNS resolution |
| `dig <EFS-DNS>` | Inspect DNS response |
| `aws efs describe-file-systems` | Inspect EFS file systems |
| `aws efs describe-mount-targets` | Inspect mount targets |
| `terraform validate` | Validate Terraform configuration |
| `terraform plan` | Inspect proposed infrastructure changes |
| `terraform state show <address>` | Inspect a resource in Terraform state |

## 11.10 Recommended Troubleshooting Workflow

When EFS is not working, investigate in this order:

1. **File system:** Is the EFS file system available?
2. **Mount target:** Does a mount target exist in the required AZ?
3. **Network:** Can EC2 reach the mount target?
4. **Security:** Is TCP 2049 allowed?
5. **DNS:** Can the EC2 instance resolve the EFS DNS name?
6. **Client:** Is the EFS mount helper installed?
7. **Mount:** Is the file system mounted successfully?
8. **Permissions:** Can the application user access the files?

### Key Takeaways

- Most EFS mount failures involve networking, security groups, DNS, or client configuration.
- TCP port 2049 is essential for NFS communication.
- A successful mount does not guarantee correct file permissions.
- Terraform errors and Linux mount errors require different investigation methods.
- Always identify the root cause before changing infrastructure.


# 12. Amazon EFS Interview Questions

## 12.1 Basic Interview Questions

### Q1. What is Amazon EFS?

Amazon Elastic File System (EFS) is a fully managed, elastic file storage service provided by AWS. It allows multiple EC2 instances to access the same shared file system simultaneously.

### Q2. What is the difference between EBS and EFS?

| Feature | EBS | EFS |
|---|---|---|
| Storage type | Block storage | File storage |
| Access | Typically attached to EC2 | Shared across multiple clients |
| Protocol | Block device interface | NFS |
| Scaling | Volume capacity managed by user | Automatically grows and shrinks |
| Use case | OS disks, databases | Shared application files |

### Q3. Can multiple EC2 instances access the same EFS?

Yes. Multiple EC2 instances can mount and access the same EFS file system simultaneously, provided they have network connectivity and appropriate permissions.

### Q4. What is an EFS Mount Target?

A mount target is a network endpoint that allows EC2 instances to connect to an EFS file system within a VPC.

It provides a private IP address through which clients access EFS.

### Q5. Which protocol does EFS use?

Amazon EFS uses Network File System (NFS), specifically NFSv4.1 for Linux clients.

### Q6. Which port is required for EFS communication?

TCP port `2049` is used for NFS communication.

### Q7. Does EFS data survive EC2 termination?

Yes. EFS storage is independent of EC2 instance lifecycle. Terminating an EC2 instance does not automatically delete its EFS data.

### Q8. Does EFS automatically create mount targets?

No. Mount targets must be created separately to provide network access to the file system.

### Q9. What are EFS Access Points?

EFS Access Points are application-specific entry points that can enforce a particular POSIX user identity and root directory when clients access the file system.

### Q10. What is the difference between Regional and One Zone EFS?

- **Regional:** Stores data redundantly across multiple Availability Zones.
- **One Zone:** Stores data in a single Availability Zone.

Regional EFS is generally suitable when multi-AZ storage resilience is required.

## 12.2 Terraform-Specific Interview Questions

### Q11. Which Terraform resource creates an EFS file system?

```hcl
resource "aws_efs_file_system" "example" {
  encrypted = true

  tags = {
    Name = "application-efs"
  }
}
```

The resource is `aws_efs_file_system`.

### Q12. Which Terraform resource creates an EFS Mount Target?

```hcl
resource "aws_efs_mount_target" "example" {
  file_system_id  = aws_efs_file_system.example.id
  subnet_id       = var.subnet_id
  security_groups = [aws_security_group.efs.id]
}
```

The resource is `aws_efs_mount_target`.

### Q13. How do you connect an EFS file system to an EC2 instance using Terraform?

You generally need:

1. An EFS file system.
2. An EFS mount target.
3. An EFS security group allowing inbound TCP 2049 from the EC2 security group.
4. Network connectivity between EC2 and the mount target.
5. EFS client utilities installed on EC2.
6. A mount command or persistent mount configuration.

### Q14. How does Terraform manage dependencies between EFS and mount targets?

Terraform uses resource references to create implicit dependencies.

For example:

```hcl
file_system_id = aws_efs_file_system.example.id
```

Terraform understands that the file system must exist before creating the mount target.

### Q15. What happens if you change the EFS tags in Terraform?

Terraform generally updates the tags in place. The file system does not need to be recreated.

### Q16. Can you change EFS performance mode after creation?

No. EFS performance mode is selected when the file system is created and cannot be changed afterward. A new file system and data migration may be required.

### Q17. Can you change EFS throughput mode?

Yes. Throughput mode can be changed through supported AWS operations and Terraform updates without recreating the file system in typical supported configurations.

### Q18. How do you protect an EFS resource from accidental Terraform deletion?

Use the Terraform lifecycle argument:

```hcl
lifecycle {
  prevent_destroy = true
}
```

This blocks Terraform plans that would destroy the protected resource while this lifecycle rule remains in its configuration.

### Q19. How can you inspect EFS resources managed by Terraform?

```bash
terraform state list
```

Inspect a particular resource:

```bash
terraform state show aws_efs_file_system.example
```

### Q20. What should you verify before running `terraform destroy` on EFS?

- Whether the file system contains important data.
- Whether backups exist.
- Whether mount targets and dependent resources will be deleted.
- Whether the destruction is intentional.

## 12.3 Scenario-Based Interview Questions

### Q21. You have two EC2 instances behind an Application Load Balancer. Both instances need access to the same uploaded files. What would you use?

**Answer:**

I would use Amazon EFS as shared storage.

Both EC2 instances would mount the same EFS file system. When one instance writes a file, the other instance can access it through the shared file system, subject to permissions and application-level coordination.

### Q22. Your EC2 instance cannot mount EFS. How would you troubleshoot it?

**Answer:**

I would investigate systematically:

1. Verify that the EFS file system exists and is available.
2. Check whether mount targets exist.
3. Verify security group rules.
4. Confirm TCP 2049 connectivity.
5. Check DNS resolution.
6. Verify that EFS utilities are installed.
7. Inspect the mount error and relevant system logs.

### Q23. Your EFS mount command returns a connection timeout. What could be wrong?

**Answer:**

The most likely causes are network connectivity problems, blocked TCP port 2049, incorrect security group rules, restrictive network ACLs, or an unavailable mount target.

I would test connectivity to the mount target IP using:

```bash
nc -zv <EFS-MOUNT-TARGET-IP> 2049
```

### Q24. Two EC2 instances mount EFS, but one cannot write files. What would you check?

**Answer:**

I would check:
- Linux user identity.
- File and directory ownership.
- POSIX permissions.
- EFS Access Point configuration, if used.

A successful mount does not guarantee write permissions.

### Q25. Your company wants shared storage across multiple Availability Zones. Which EFS configuration would you choose?

**Answer:**

I would choose Regional EFS and create mount targets in the required Availability Zones.

This provides multi-AZ storage resilience and allows clients to access EFS through local mount targets.

### Q26. What happens if an EC2 instance is terminated while using EFS?

**Answer:**

The EC2 instance is terminated, but the EFS file system and its data remain available. Another authorized EC2 instance can mount the same file system.

### Q27. Your Terraform plan shows that an EFS file system will be replaced. What would you do?

**Answer:**

I would not immediately apply the plan.

I would:
1. Identify which argument is forcing replacement.
2. Check whether the change is necessary.
3. Review the data migration requirements.
4. Confirm backups.
5. Plan a migration to a new file system if required.
6. Apply only after validating the migration strategy.

### Q28. Can EFS replace EBS for every workload?

**Answer:**

No. EFS is file storage, while EBS provides block storage.

EBS is suitable for workloads requiring block devices, such as operating system disks and many database configurations. EFS is suitable for shared file access across multiple instances.

## 12.4 Important Interview Concepts to Revise

| Concept | What to remember |
|---|---|
| EFS | Managed elastic file storage |
| EBS | Block storage |
| Mount Target | Network endpoint for EFS |
| NFS | Network File System |
| TCP 2049 | NFS communication port |
| Access Point | Application-specific access configuration |
| Regional EFS | Data redundancy across multiple AZs |
| One Zone EFS | Storage in one AZ |
| Terraform resource | `aws_efs_file_system` |
| Mount target resource | `aws_efs_mount_target` |
| Terraform dependency | Resource references |
| Data protection | Backups and recovery planning |

### Key Takeaways

- Understand the difference between EBS and EFS.
- Know how mount targets and security groups work.
- Understand NFS and TCP port 2049.
- Be able to explain how Terraform creates EFS infrastructure.
- Practice troubleshooting connection and permission issues.
- Be prepared to explain a shared-storage architecture involving multiple EC2 instances.

# 13. Key Takeaways — Amazon EFS

## 13.1 What You Learned

Amazon Elastic File System (EFS) is a managed, elastic file storage service that allows multiple clients to access shared files simultaneously.

Important concepts:

- EFS provides shared file storage.
- Multiple EC2 instances can mount the same EFS file system.
- EFS uses NFS for file access.
- NFS communication uses TCP port 2049.
- EFS storage is independent of EC2 instance lifecycle.
- Regional EFS stores data redundantly across multiple Availability Zones.

## 13.2 Important EFS Components

| Component | Purpose |
|---|---|
| EFS File System | Stores files and directories |
| Mount Target | Provides network access to EFS |
| VPC | Provides network environment |
| Security Group | Controls network access |
| NFS | Protocol used to access EFS |
| Access Point | Provides application-specific access configuration |

## 13.3 Important Terraform Resources

| Terraform Resource | Purpose |
|---|---|
| `aws_efs_file_system` | Creates an EFS file system |
| `aws_efs_mount_target` | Creates an EFS mount target |
| `aws_efs_access_point` | Creates an EFS Access Point |
| `aws_security_group` | Controls EFS network access |

## 13.4 Important Terraform Arguments

| Argument | Purpose |
|---|---|
| `creation_token` | Identifies the file system creation request |
| `encrypted` | Enables encryption at rest |
| `kms_key_id` | Specifies the KMS key |
| `performance_mode` | Defines file system performance mode |
| `throughput_mode` | Defines throughput configuration |
| `provisioned_throughput_in_mibps` | Configures provisioned throughput |
| `availability_zone_name` | Selects the AZ for One Zone EFS |
| `lifecycle_policy` | Configures storage lifecycle transitions |
| `tags` | Adds resource metadata |

## 13.5 Important Differences: EBS vs EFS

| Feature | EBS | EFS |
|---|---|---|
| Storage type | Block | File |
| Primary access model | Attached block device | Shared network file system |
| Multiple EC2 access | Depends on volume type and configuration | Designed for concurrent multi-client access |
| Scaling | Volume capacity management | Elastic storage |
| Common use case | OS disks, application disks | Shared application files |

## 13.6 EFS Architecture

A typical shared-storage architecture:

```text
              Application Users
                      |
                      v
             Application Load Balancer
                      |
              -------------------
              |                 |
              v                 v
           EC2-A              EC2-B
              |                 |
              |                 |
              v                 v
          EFS Mount          EFS Mount
             Target             Target
              |                 |
              -------------------
                      |
                      v
                EFS File System
                      |
               Shared File Data
```

Both EC2 instances access the same file system.

## 13.7 Important Commands

Terraform commands:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform state list
terraform state show <resource-address>
terraform destroy
```

AWS CLI commands:

```bash
aws efs describe-file-systems

aws efs describe-mount-targets \
  --file-system-id fs-xxxxxxxx
```

Linux commands:

```bash
df -h

mount | grep efs

ls -la /mnt/efs

nc -zv <EFS-MOUNT-TARGET-IP> 2049
```

## 13.8 Production Best Practices

1. Enable encryption at rest.
2. Use TLS when mounting EFS where appropriate.
3. Restrict NFS access to trusted security groups.
4. Create mount targets in the required Availability Zones.
5. Configure backups and test recovery.
6. Monitor storage and throughput usage.
7. Configure appropriate Linux permissions.
8. Use EFS Access Points when application-specific access controls are needed.
9. Review Terraform plans before modifying or deleting EFS.
10. Avoid accidental destruction of important file systems.

## 13.9 Final Revision Checklist

- [ ] Understand EFS and its use cases.
- [ ] Understand EBS vs EFS.
- [ ] Understand EFS architecture.
- [ ] Understand mount targets.
- [ ] Understand Regional vs One Zone.
- [ ] Understand NFS and TCP 2049.
- [ ] Understand EFS security groups.
- [ ] Understand Access Points.
- [ ] Understand performance and throughput modes.
- [ ] Understand EFS encryption and backups.
- [ ] Understand Terraform EFS resources.
- [ ] Understand Terraform dependencies and lifecycle.
- [ ] Understand EFS troubleshooting.
- [ ] Practice shared-storage implementation.

## 13.10 Final Summary

Amazon EFS provides scalable, shared file storage for applications running across multiple EC2 instances.

From a Terraform perspective, the key learning is that creating the file system is only one part of the implementation. You must also configure mount targets, networking, security groups, and client-side mounting.

A production-ready EFS implementation requires attention to availability, security, permissions, monitoring, backups, and infrastructure lifecycle management.ff