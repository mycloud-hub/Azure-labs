terraform {
  required_providers {
    azurerm = {
        source = "hashicorp/azurerm"
        version = "~> 5.16.0"  #version of the AzureRM Provider
    }
  }
  required_version = ">= 1.17.0" #version of Terraform
}

provider "azurerm" {
    features {
      
    }
  
}