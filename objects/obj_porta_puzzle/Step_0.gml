if (global.alavanca_ancestral_ativada)
{
    aberta = true;

    if (instance_exists(colisor))
    {
        with (colisor)
        {
            instance_destroy();
        }
    }

    instance_destroy();
}