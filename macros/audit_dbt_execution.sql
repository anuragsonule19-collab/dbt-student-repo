
{% macro audit_dbt_execution(results) %}

    {% if execute %}

        {% set account_id = env_var('DBT_CLOUD_ACCOUNT_ID', '') %}
        {% set project_id = env_var('DBT_CLOUD_PROJECT_ID', '') %}
        {% set job_id = env_var('DBT_CLOUD_JOB_ID', '') %}
        {% set job_name = env_var('DBT_CLOUD_JOB_NAME', 'DBT_JOB') %}
        {% set run_id = env_var('DBT_CLOUD_RUN_ID', '') %}

        {% set invocation = invocation_id %}
        {% set start_time = run_started_at.isoformat() %}

        {% set ns = namespace(
            values=[],
            overall_status='SUCCESS'
        ) %}

        {% for res in results %}
            {% if res.status in ['error', 'fail'] %}
                {% set ns.overall_status = 'FAILED' %}
            {% elif res.status == 'warn' and ns.overall_status == 'SUCCESS' %}
                {% set ns.overall_status = 'SUCCESS_WITH_WARNINGS' %}
            {% endif %}
        {% endfor %}

        {% for res in results %}

            {% set node = res.node %}

            {% set model_name = node.name | string | replace("'", "''") %}
            {% set model_type = node.resource_type | string | replace("'", "''") %}
            {% set model_status = res.status | string | upper %}
            {% set execution_time = res.execution_time | default(0, true) %}
            {% set error_message = res.message | default('', true) | string | replace("'", "''") %}

            {% set row %}
                (
                    TRY_TO_NUMBER(NULLIF('{{ account_id }}', '')),
                    TRY_TO_NUMBER(NULLIF('{{ project_id }}', '')),
                    TRY_TO_NUMBER(NULLIF('{{ job_id }}', '')),
                    '{{ job_name | replace("'", "''") }}',
                    TRY_TO_NUMBER(NULLIF('{{ run_id }}', '')),
                    '{{ invocation }}',
                    '{{ ns.overall_status }}',
                    '{{ start_time }}'::TIMESTAMP_TZ,
                    CURRENT_TIMESTAMP()::TIMESTAMP_TZ,
                    '{{ model_name }}',
                    '{{ model_type }}',
                    '{{ model_status }}',
                    {{ execution_time }},
                    '{{ error_message }}',
                    CURRENT_TIMESTAMP()::TIMESTAMP_TZ
                )
            {% endset %}

            {% do ns.values.append(row | trim) %}

        {% endfor %}

        {% if ns.values | length == 0 %}

            {% set empty_row %}
                (
                    TRY_TO_NUMBER(NULLIF('{{ account_id }}', '')),
                    TRY_TO_NUMBER(NULLIF('{{ project_id }}', '')),
                    TRY_TO_NUMBER(NULLIF('{{ job_id }}', '')),
                    '{{ job_name | replace("'", "''") }}',
                    TRY_TO_NUMBER(NULLIF('{{ run_id }}', '')),
                    '{{ invocation }}',
                    'NO_MODEL_RESULTS',
                    '{{ start_time }}'::TIMESTAMP_TZ,
                    CURRENT_TIMESTAMP()::TIMESTAMP_TZ,
                    NULL,
                    NULL,
                    NULL,
                    0,
                    NULL,
                    CURRENT_TIMESTAMP()::TIMESTAMP_TZ
                )
            {% endset %}

            {% do ns.values.append(empty_row | trim) %}

        {% endif %}

        {% set insert_sql %}

            INSERT INTO AIRBNB.STAGING.DBT_EXECUTION_LOG
            (
                ACCOUNT_ID,
                PROJECT_ID,
                JOB_ID,
                JOB_NAME,
                RUN_ID,
                INVOCATION_ID,
                RUN_STATUS,
                RUN_STARTED_AT,
                RUN_FINISHED_AT,
                MODEL_NAME,
                MODEL_TYPE,
                MODEL_STATUS,
                MODEL_EXECUTION_TIME,
                ERROR_MESSAGE,
                LOG_CREATED_AT
            )

            VALUES
            {{ ns.values | join(',') }}

        {% endset %}

        {% do run_query(insert_sql) %}

        {{ log('DBT execution audit records inserted successfully', info=true) }}

    {% endif %}

{% endmacro %}
