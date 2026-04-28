const { app } = require('@azure/functions');
const sql = require('mssql');

const dbConfig = {
    user: 'sa',
    password: 'YourStrong!Passw0rd',
    server: 'localhost',
    database: 'FormulariosDB',
    options: {
        encrypt: false,
        trustServerCertificate: true,
        enableArithAbort: true
    },
    port: 1433
};

app.http('GetFormulario', {
    methods: ['GET', 'POST', 'OPTIONS'],
    authLevel: 'anonymous',
    handler: async (request, context) => {
        context.log('Obteniendo estructura del formulario...');
        
        // Manejar preflight request (CORS)
        if (request.method === 'OPTIONS') {
            return {
                status: 204,
                headers: {
                    'Access-Control-Allow-Origin': '*',
                    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
                    'Access-Control-Allow-Headers': 'Content-Type'
                }
            };
        }
        
        try {
            await sql.connect(dbConfig);
            
            const fieldsResult = await sql.query(`
                SELECT * FROM FormFields 
                ORDER BY [order]
            `);
            
            const formulario = {
                title: "Formulario dinámico de Contratación de Servicio",
                description: "Complete sus datos para contratar nuestro servicio de internet",
                fields: []
            };
            
            for (const field of fieldsResult.recordset) {
                const fieldData = {
                    id: field.fieldId,
                    name: field.name,
                    label: field.label,
                    type: field.type,
                    required: field.required === true,
                    placeholder: field.placeholder || '',
                    defaultValue: field.defaultValue || null
                };
                
                if (field.type === 'select' || field.type === 'radio') {
                    const optionsResult = await sql.query`
                        SELECT optionValue, optionLabel 
                        FROM FieldOptions 
                        WHERE fieldId = ${field.fieldId}
                        ORDER BY [order]
                    `;
                    fieldData.options = optionsResult.recordset.map(opt => ({
                        value: opt.optionValue,
                        label: opt.optionLabel
                    }));
                }
                
                formulario.fields.push(fieldData);
            }
            
            return {
                status: 200,
                headers: {
                    'Content-Type': 'application/json',
                    'Access-Control-Allow-Origin': '*'
                },
                body: JSON.stringify(formulario)
            };
            
        } catch (error) {
            context.log.error('Error:', error);
            return {
                status: 500,
                headers: {
                    'Content-Type': 'application/json',
                    'Access-Control-Allow-Origin': '*'
                },
                body: JSON.stringify({ error: 'Error al obtener el formulario: ' + error.message })
            };
        }
    }
});