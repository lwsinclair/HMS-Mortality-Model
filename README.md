## Michigan Hospital Medicine Safety's Sepsis Initiative Mortality Model

## Overview
This repository contains the implementation of the Michigan Hospital Medicine Safety's risk-adjusted 30-day mortality model used in the sepsis initiative.

## When using this resource, please cite
Prescott HC, Heath M, Munroe ES, et al. Development and Validation of the Hospital Medicine Safety Sepsis Initiative Mortality Model. Chest. 2024;166(5):1035-1045. doi:10.1016/j.chest.2024.06.3769

## Contents
1. HMS_RiskAdjusted_MortalityModel.sas – SAS script to apply the model to new data
2. MortalityModelDataDictionary.xlsx – Definitions and variable names for all required variables

## How to Use
1. Load your dataset into SAS as input_data
2. Ensure all variables match required names and coding
3. Run HMS_RiskAdjusted_MortalityModel.sas
4. Obtain output dataset: predicted_output
