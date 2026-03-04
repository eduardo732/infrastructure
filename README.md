# README - Infraestructura Terraform para AWS

## 📋 Introducción

Este documento explica la estructura inicial de archivos de Terraform y el propósito de cada uno. Estos archivos son fundamentales para organizar y gestionar infraestructura como código (IaC) de manera profesional y escalable.

---

## 🗂️ Archivos Principales de Terraform

### 1. **provider.tf**

**¿Para qué sirve?**
- Define los proveedores de servicios cloud que utilizarás (en este caso AWS)
- Configura la autenticación y región de AWS
- Especifica las versiones de Terraform y de los providers

**¿Por qué se debe crear?**
- **Separación de responsabilidades**: Mantiene la configuración del proveedor aislada del código de infraestructura
- **Versionado**: Permite fijar versiones específicas de providers para evitar cambios inesperados
- **Reutilización**: Facilita cambiar de región o cuenta AWS sin modificar el código principal
- **Buenas prácticas**: Es el estándar de la industria separar la configuración del provider

**Ejemplo típico:**
```hcl
terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
```

---

### 2. **variables.tf**

**¿Para qué sirve?**
- Declara todas las variables de entrada que tu infraestructura necesita
- Define tipos de datos, valores por defecto y descripciones
- Documenta qué parámetros son configurables

**¿Por qué se debe crear?**
- **Flexibilidad**: Permite reutilizar el mismo código con diferentes valores
- **Documentación**: Cada variable puede tener una descripción que explica su propósito
- **Validación**: Puedes agregar reglas de validación para los valores de entrada
- **Seguridad**: Evita hardcodear valores sensibles directamente en el código
- **Ambientes múltiples**: Facilita tener diferentes configuraciones para dev, staging, prod

**Ejemplo típico:**
```hcl
variable "aws_region" {
  description = "Región de AWS donde se desplegará la infraestructura"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Ambiente de despliegue (dev, staging, prod)"
  type        = string
  
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "El ambiente debe ser dev, staging o prod"
  }
}

variable "project_name" {
  description = "Nombre del proyecto para etiquetado de recursos"
  type        = string
}
```

---

### 3. **terraform.tfvars**

**¿Para qué sirve?**
- Contiene los valores reales para las variables declaradas en `variables.tf`
- Es el archivo donde defines los valores específicos para tu despliegue

**¿Por qué se debe crear?**
- **Separación de configuración**: Separa la declaración de variables de sus valores
- **Seguridad**: Este archivo típicamente NO se sube a Git (se incluye en .gitignore) porque puede contener información sensible
- **Simplicidad**: Terraform lo carga automáticamente sin necesidad de especificarlo
- **Múltiples ambientes**: Puedes tener `dev.tfvars`, `prod.tfvars`, etc.

**Ejemplo típico:**
```hcl
aws_region   = "us-east-1"
environment  = "dev"
project_name = "mi-aplicacion"
```

**⚠️ IMPORTANTE**: Agrega `terraform.tfvars` a tu `.gitignore` si contiene datos sensibles. Para ambientes múltiples, usa archivos como `dev.tfvars.example` como plantillas.

---

### 4. **main.tf**

**¿Para qué sirve?**
- Es el archivo principal donde defines los recursos de AWS que quieres crear
- Contiene las llamadas a módulos y recursos principales
- Orquesta toda tu infraestructura

**¿Por qué se debe crear?**
- **Punto de entrada**: Es el archivo principal que Terraform busca por defecto
- **Organización**: Mantiene la lógica principal de infraestructura en un lugar central
- **Simplicidad**: Para proyectos pequeños, puede contener toda la infraestructura
- **Orquestación de módulos**: Para proyectos grandes, coordina los diferentes módulos

**Ejemplo típico:**
```hcl
module "vpc" {
  source = "./modules/vpc"
  
  vpc_cidr    = var.vpc_cidr
  environment = var.environment
  project     = var.project_name
}

module "ec2" {
  source = "./modules/ec2"
  
  vpc_id      = module.vpc.vpc_id
  subnet_ids  = module.vpc.private_subnet_ids
  environment = var.environment
}
```

---

### 5. **outputs.tf**

**¿Para qué sirve?**
- Define qué valores de tu infraestructura quieres exponer después del despliegue
- Muestra información importante como IPs, DNS, IDs de recursos, etc.

**¿Por qué se debe crear?**
- **Visibilidad**: Permite ver información importante sin buscar en la consola de AWS
- **Integración**: Los outputs pueden ser consumidos por otros módulos o proyectos Terraform
- **Automatización**: Scripts externos pueden usar estos valores
- **Documentación en vivo**: Muestra el estado actual de recursos importantes

**Ejemplo típico:**
```hcl
output "vpc_id" {
  description = "ID de la VPC creada"
  value       = module.vpc.vpc_id
}

output "alb_dns_name" {
  description = "DNS del Application Load Balancer"
  value       = module.alb.dns_name
}

output "rds_endpoint" {
  description = "Endpoint de la base de datos RDS"
  value       = module.rds.endpoint
  sensitive   = true  # No se muestra en logs por ser información sensible
}
```

---

## 📁 Estructura de Módulos

La carpeta `modules/` contiene módulos reutilizables para cada servicio de AWS:

```
modules/
├── alb/          # Application Load Balancer
├── cloudfront/   # CDN de AWS
├── ec2/          # Instancias de servidor
├── rds/          # Bases de datos relacionales
├── s3/           # Almacenamiento de objetos
├── security/     # Security Groups, IAM, etc.
└── vpc/          # Red virtual privada
```

**¿Por qué usar módulos?**
- **Reutilización**: El mismo módulo se usa en múltiples proyectos
- **Mantenibilidad**: Cambios en un módulo afectan todos los usos
- **Abstracción**: Oculta complejidad detrás de una interfaz simple
- **Testing**: Puedes probar módulos de forma aislada
- **Colaboración**: Diferentes equipos pueden trabajar en diferentes módulos

---

## 🚀 Flujo de Trabajo Típico

1. **Inicialización**: `terraform init`
   - Descarga los providers necesarios
   - Inicializa el backend
   - Prepara los módulos

2. **Planificación**: `terraform plan`
   - Muestra qué cambios se aplicarán
   - Valida la configuración
   - No modifica nada en AWS

3. **Aplicación**: `terraform apply`
   - Crea/modifica/elimina recursos en AWS
   - Pide confirmación antes de aplicar
   - Actualiza el estado (terraform.tfstate)

4. **Destrucción**: `terraform destroy`
   - Elimina todos los recursos creados
   - Útil para ambientes de desarrollo

---

## 📝 Archivos Adicionales Importantes

### **.gitignore**
Debes crear un `.gitignore` con al menos:
```
# Terraform
*.tfstate
*.tfstate.*
.terraform/
.terraform.lock.hcl
terraform.tfvars  # Solo si contiene datos sensibles
*.tfplan
crash.log

# AWS
.aws/
*.pem
```

### **backend.tf** (Opcional pero recomendado)
Para producción, configura un backend remoto:
```hcl
terraform {
  backend "s3" {
    bucket = "mi-empresa-terraform-state"
    key    = "infra/terraform.tfstate"
    region = "us-east-1"
    
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
```

**¿Por qué?**
- Trabajo en equipo: múltiples personas pueden trabajar en la misma infraestructura
- Seguridad: el estado se guarda cifrado en S3
- Bloqueos: DynamoDB previene modificaciones concurrentes
- Respaldos: S3 puede tener versionado activado

---

## 🎯 Mejores Prácticas

1. **Nunca edites terraform.tfstate manualmente** - Terraform lo gestiona automáticamente

2. **Usa nombrado consistente** - Sigue convenciones como `<recurso>_<nombre>_<atributo>`

3. **Comenta tu código** - Explica decisiones de arquitectura no obvias

4. **Versionado** - Usa Git y haz commits atómicos por cambio lógico

5. **Validación** - Ejecuta `terraform validate` y `terraform fmt` antes de commit

6. **Outputs sensibles** - Marca como `sensitive = true` passwords, keys, etc.

7. **Variables con defaults** - Proporciona valores por defecto sensatos cuando sea posible

8. **Documentación** - Mantén este README actualizado con cambios en la arquitectura

---

## 📚 Recursos de Aprendizaje

- [Documentación oficial de Terraform](https://www.terraform.io/docs)
- [Documentación del Provider AWS](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)

---

## 🤝 Contribuciones

Si trabajas en equipo, documenta aquí:
- Proceso de revisión de código
- Cómo probar cambios de infraestructura
- Contactos de personas responsables
- Procedimientos de emergencia

---

**Fecha de última actualización**: Marzo 2026
**Mantenedor**: @eduuudev
